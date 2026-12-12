const $=id=>document.getElementById(id);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const gradeLabel=n=>({0:'Incorrect',1:'Very Poor',2:'Poor',3:'Poor',4:'Fair',5:'Average',6:'Good',7:'Very Good',8:'Excellent',9:'Excellent',10:'Outstanding'}[Number(n)]||'Not marked');
function msg(id,text,error=false){const e=$(id);if(e){e.textContent=text;e.className=error?'msg error':'msg';}}
async function currentProfile(){if(!dbClient)throw new Error(window.__SUPABASE_INIT_ERROR__?.message||'The CBT connection could not start. Please refresh the page and check your internet connection.');const {data:{user},error}=await dbClient.auth.getUser();if(error||!user)return null;const {data,error:e}=await dbClient.from('profiles').select('*').eq('id',user.id).maybeSingle();if(e)throw e;if(!data||!data.is_active)throw new Error('Your account is inactive or has no profile. Contact the administrator.');return data;}
async function requireRole(role){const p=await currentProfile();if(!p){location.href='index.html';return null;}if(p.role!==role){alert('This account does not have permission to open this dashboard.');await dbClient.auth.signOut();location.href='index.html';return null;}return p;}
async function logout(){await recordSchoolActivity('logout');await dbClient.auth.signOut();location.href='index.html';}

async function recordSchoolActivity(action){
  try{
    const {data:{user}}=await dbClient.auth.getUser();
    if(!user)return;
    const {data:profile}=await dbClient.from('profiles').select('role').eq('id',user.id).maybeSingle();
    await dbClient.from('school_activity_logs').insert({
      actor_id:user.id, actor_role:profile?.role||null, action,
      entity_type:'authentication', summary:action==='login'?'User signed in':'User signed out'
    });
  }catch(e){console.warn('Activity event could not be recorded:',e.message);}
}


// Automatic inactivity logout for every authenticated role.
// Activity is shared across tabs in the same browser so an active tab keeps
// the user's other open CBT tabs alive as well.
const CBT_IDLE_TIMEOUT_MS = 10 * 60 * 1000;
const CBT_IDLE_CHECK_MS = 5000;
const CBT_LAST_ACTIVITY_KEY = 'genii_cbt_last_activity_at';
let cbtIdleTimer = null;
let cbtIdleCheckTimer = null;
let cbtIdleLogoutInProgress = false;
let cbtIdleSessionUserId = null;
let cbtLastActivityWrite = 0;
let cbtFallbackLastActivity = 0;

function cbtReadLastActivity(){
  try{
    const value = Number(localStorage.getItem(CBT_LAST_ACTIVITY_KEY));
    return Number.isFinite(value) && value > 0 ? value : cbtFallbackLastActivity;
  }catch(e){ return cbtFallbackLastActivity; }
}
function cbtWriteLastActivity(value){
  cbtFallbackLastActivity = value;
  try{ localStorage.setItem(CBT_LAST_ACTIVITY_KEY,String(value)); }catch(e){}
}
function cbtStopIdleMonitor(){
  if(cbtIdleTimer) clearTimeout(cbtIdleTimer);
  if(cbtIdleCheckTimer) clearInterval(cbtIdleCheckTimer);
  cbtIdleTimer = null;
  cbtIdleCheckTimer = null;
  cbtIdleSessionUserId = null;
}
function cbtScheduleIdleCheck(){
  if(cbtIdleTimer) clearTimeout(cbtIdleTimer);
  const last = cbtReadLastActivity();
  if(!last){ cbtWriteLastActivity(Date.now()); return cbtScheduleIdleCheck(); }
  const remaining = CBT_IDLE_TIMEOUT_MS - (Date.now() - last);
  if(remaining <= 0){ cbtExpireIdleSession(); return; }
  cbtIdleTimer = setTimeout(cbtExpireIdleSession, remaining + 50);
}
function cbtMarkActivity(){
  if(!cbtIdleSessionUserId || cbtIdleLogoutInProgress) return;
  const now = Date.now();
  // Avoid excessive localStorage writes while still syncing activity promptly.
  if(now - cbtLastActivityWrite >= 1000){
    cbtLastActivityWrite = now;
    cbtWriteLastActivity(now);
  }
  cbtScheduleIdleCheck();
}
async function cbtExpireIdleSession(){
  if(!cbtIdleSessionUserId || cbtIdleLogoutInProgress) return;
  // Re-read shared activity: another open tab may have been active.
  if(Date.now() - cbtReadLastActivity() < CBT_IDLE_TIMEOUT_MS){ cbtScheduleIdleCheck(); return; }
  cbtIdleLogoutInProgress = true;
  cbtStopIdleMonitor();
  try{ await dbClient.auth.signOut({scope:'local'}); }
  catch(e){ console.warn('Automatic sign-out encountered an error:',e?.message||e); }
  location.replace('index.html?reason=idle');
}
function cbtStartIdleMonitor(user){
  if(!user?.id) return;
  cbtIdleSessionUserId = user.id;
  cbtIdleLogoutInProgress = false;
  // Preserve the timestamp on refresh; initialize it for a new browser session.
  if(!cbtReadLastActivity()){
    const now = Date.now();
    cbtWriteLastActivity(now);
    cbtLastActivityWrite = now;
  }
  cbtScheduleIdleCheck();
  if(cbtIdleCheckTimer) clearInterval(cbtIdleCheckTimer);
  cbtIdleCheckTimer = setInterval(()=>{
    if(Date.now() - cbtReadLastActivity() >= CBT_IDLE_TIMEOUT_MS) cbtExpireIdleSession();
  },CBT_IDLE_CHECK_MS);
}
['pointerdown','keydown','touchstart','scroll','wheel','input','change'].forEach(type=>{
  window.addEventListener(type,cbtMarkActivity,{capture:true,passive:true});
});
window.addEventListener('storage',event=>{
  if(event.key === CBT_LAST_ACTIVITY_KEY && cbtIdleSessionUserId) cbtScheduleIdleCheck();
});
if(dbClient?.auth?.onAuthStateChange){
  dbClient.auth.onAuthStateChange((event,session)=>{
    if(session?.user){
      if(event === 'SIGNED_IN'){
        const now = Date.now();
        cbtWriteLastActivity(now);
        cbtLastActivityWrite = now;
      }
      cbtStartIdleMonitor(session.user);
    }else{
      cbtStopIdleMonitor();
      if(event === 'SIGNED_OUT' && !cbtIdleLogoutInProgress && !/index\.html$/i.test(location.pathname)){
        location.replace('index.html');
      }
    }
  });
}
