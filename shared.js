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


// Ten-minute inactivity logout for Admin, Teacher and Student accounts.
// Only real user interaction resets the clock. Returning to a tab checks expiry;
// it does NOT count as activity. The timestamp is scoped to this browser tab.
const CBT_IDLE_TIMEOUT_MS = 10 * 60 * 1000;
const CBT_IDLE_WARNING_MS = 9 * 60 * 1000;
const CBT_IDLE_CHECK_MS = 1000;
let cbtIdleTimer = null, cbtIdleWarningTimer = null, cbtIdleCheckTimer = null;
let cbtIdleLogoutInProgress = false, cbtIdleSessionUserId = null;
let cbtLastActivityWrite = 0, cbtFallbackLastActivity = 0, cbtWarningShown = false;
let cbtLastPointerMove = {x: null, y: null, at: 0};

function cbtActivityKey(){
  return cbtIdleSessionUserId ? `genii_cbt_last_activity_at_${cbtIdleSessionUserId}` : null;
}
function cbtReadLastActivity(){
  const key = cbtActivityKey();
  let value = 0;
  try { value = Number(key && sessionStorage.getItem(key)); } catch(e) {}
  if (!Number.isFinite(value) || value <= 0) value = 0;
  // Keep the in-memory timestamp authoritative if storage is unavailable or
  // an event has updated this tab more recently than the stored value.
  value = Math.max(value, cbtFallbackLastActivity);
  // Protect against a corrupt/future timestamp preventing expiry indefinitely.
  if (value > Date.now() + 5000) value = Date.now();
  return value;
}
function cbtWriteLastActivity(value){
  cbtFallbackLastActivity = value;
  const key = cbtActivityKey();
  try { if(key) sessionStorage.setItem(key, String(value)); } catch(e) {}
}
function cbtShowIdleWarning(){
  if(cbtWarningShown || !cbtIdleSessionUserId) return;
  cbtWarningShown = true;
  let el = document.getElementById('cbtIdleWarning');
  if(!el){
    el = document.createElement('div');
    el.id = 'cbtIdleWarning';
    el.setAttribute('role','alert');
    el.style.cssText = 'position:fixed;z-index:99999;left:50%;bottom:22px;transform:translateX(-50%);max-width:min(92vw,560px);padding:14px 18px;border-radius:10px;background:#7a3d00;color:#fff;font-weight:600;box-shadow:0 5px 24px #0004;text-align:center';
    document.body.appendChild(el);
  }
  el.textContent = 'You will be signed out in 1 minute due to inactivity. Move your mouse, touch the screen, or press a key to remain signed in.';
}
function cbtClearIdleWarning(){
  const el = document.getElementById('cbtIdleWarning');
  if(el) el.remove();
  cbtWarningShown = false;
}
function cbtStopIdleMonitor(){
  if(cbtIdleTimer) clearTimeout(cbtIdleTimer);
  if(cbtIdleWarningTimer) clearTimeout(cbtIdleWarningTimer);
  if(cbtIdleCheckTimer) clearInterval(cbtIdleCheckTimer);
  cbtIdleTimer = cbtIdleWarningTimer = cbtIdleCheckTimer = null;
  cbtIdleSessionUserId = null;
  cbtClearIdleWarning();
}
function cbtScheduleIdleCheck(){
  if(!cbtIdleSessionUserId || cbtIdleLogoutInProgress) return;
  if(cbtIdleTimer) clearTimeout(cbtIdleTimer);
  if(cbtIdleWarningTimer) clearTimeout(cbtIdleWarningTimer);
  const last = cbtReadLastActivity();
  if(!last){
    const now = Date.now();
    cbtWriteLastActivity(now);
    cbtLastActivityWrite = now;
    return cbtScheduleIdleCheck();
  }
  const elapsed = Math.max(0, Date.now() - last);
  const remaining = CBT_IDLE_TIMEOUT_MS - elapsed;
  if(remaining <= 0){
    cbtExpireIdleSession();
    return;
  }
  if(remaining <= CBT_IDLE_TIMEOUT_MS - CBT_IDLE_WARNING_MS) cbtShowIdleWarning();
  else cbtIdleWarningTimer = setTimeout(cbtShowIdleWarning, Math.max(0, CBT_IDLE_WARNING_MS - elapsed));
  cbtIdleTimer = setTimeout(cbtExpireIdleSession, remaining + 25);
}
function cbtMarkActivity(){
  if(!cbtIdleSessionUserId || cbtIdleLogoutInProgress) return;
  const now = Date.now();
  // Every genuine interaction resets this tab immediately and stores its
  // timestamp in this tab’s sessionStorage.
  // Pointer-move events are already throttled by the listener below.
  cbtLastActivityWrite = now;
  cbtWriteLastActivity(now);
  cbtClearIdleWarning();
  cbtScheduleIdleCheck();
}
async function cbtExpireIdleSession(){
  const userId = cbtIdleSessionUserId;
  if(!userId || cbtIdleLogoutInProgress) return;
  if(Date.now() - cbtReadLastActivity() < CBT_IDLE_TIMEOUT_MS){
    cbtScheduleIdleCheck();
    return;
  }
  cbtIdleLogoutInProgress = true;
  cbtStopIdleMonitor();
  try {
    if(dbClient?.auth) await dbClient.auth.signOut({scope:'local'});
  } catch(e) {
    console.warn('Automatic sign-out encountered an error:', e?.message || e);
  }
  // Always leave the protected page, even if the network is unavailable.
  location.replace('index.html?reason=idle');
}
function cbtCheckOnReturn(){
  if(!cbtIdleSessionUserId || cbtIdleLogoutInProgress) return;
  // Focus/visibility is not user activity. It only prompts an immediate expiry check.
  if(Date.now() - cbtReadLastActivity() >= CBT_IDLE_TIMEOUT_MS) cbtExpireIdleSession();
  else cbtScheduleIdleCheck();
}
function cbtStartIdleMonitor(user){
  if(!user?.id) return;
  if(cbtIdleSessionUserId === user.id && cbtIdleCheckTimer){
    cbtScheduleIdleCheck();
    return;
  }
  cbtStopIdleMonitor();
  cbtIdleSessionUserId = user.id;
  cbtIdleLogoutInProgress = false;
  if(!cbtReadLastActivity()){
    const now = Date.now();
    cbtWriteLastActivity(now);
    cbtLastActivityWrite = now;
  }
  cbtScheduleIdleCheck();
  // A frequent lightweight check also covers throttled or delayed timeout callbacks.
  cbtIdleCheckTimer = setInterval(() => {
    if(cbtIdleSessionUserId && !cbtIdleLogoutInProgress && Date.now() - cbtReadLastActivity() >= CBT_IDLE_TIMEOUT_MS) cbtExpireIdleSession();
  }, CBT_IDLE_CHECK_MS);
}

// Listen for deliberate user input. Pointer movement counts only when it moves
// a meaningful distance, avoiding tiny sensor jitter being treated as activity.
['pointerdown','keydown','touchstart','scroll','wheel','input','change'].forEach(type =>
  window.addEventListener(type, cbtMarkActivity, {capture:true, passive:true})
);
window.addEventListener('pointermove', event => {
  const now = Date.now();
  const x = Number(event.clientX), y = Number(event.clientY);
  const old = cbtLastPointerMove;
  const moved = old.x === null || Math.abs(x-old.x) + Math.abs(y-old.y) >= 4;
  if(moved && now-old.at >= 1000){
    cbtLastPointerMove = {x, y, at:now};
    cbtMarkActivity();
  } else if(moved) {
    cbtLastPointerMove.x = x;
    cbtLastPointerMove.y = y;
  }
}, {capture:true, passive:true});

window.addEventListener('focus', cbtCheckOnReturn);
document.addEventListener('visibilitychange', () => {
  if(document.visibilityState === 'visible') cbtCheckOnReturn();
});
window.addEventListener('pageshow', cbtCheckOnReturn);

if(dbClient?.auth?.onAuthStateChange){
  dbClient.auth.onAuthStateChange((event, session) => {
    if(session?.user){
      if(event === 'SIGNED_IN'){
        const now = Date.now();
        cbtIdleSessionUserId = session.user.id;
        cbtWriteLastActivity(now);
        cbtLastActivityWrite = now;
      }
      cbtStartIdleMonitor(session.user);
    } else {
      cbtStopIdleMonitor();
      if(event === 'SIGNED_OUT' && !cbtIdleLogoutInProgress && !/index\.html$/i.test(location.pathname)){
        location.replace('index.html');
      }
    }
  });
  dbClient.auth.getSession().then(({data,error}) => {
    if(!error && data?.session?.user) cbtStartIdleMonitor(data.session.user);
  }).catch(e => console.warn('Could not initialise inactivity monitor:', e));
}
