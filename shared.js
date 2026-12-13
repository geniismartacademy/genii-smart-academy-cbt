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
// Activity timestamps are scoped to the authenticated user and shared across that user's tabs.
const CBT_IDLE_TIMEOUT_MS = 10 * 60 * 1000;
const CBT_IDLE_WARNING_MS = 9 * 60 * 1000;
const CBT_IDLE_CHECK_MS = 5000;
let cbtIdleTimer = null, cbtIdleWarningTimer = null, cbtIdleCheckTimer = null;
let cbtIdleLogoutInProgress = false, cbtIdleSessionUserId = null;
let cbtLastActivityWrite = 0, cbtFallbackLastActivity = 0, cbtWarningShown = false, cbtLastPointerMove = 0;
function cbtActivityKey(){return cbtIdleSessionUserId ? `genii_cbt_last_activity_at_${cbtIdleSessionUserId}` : null;}
function cbtReadLastActivity(){const key=cbtActivityKey();try{const value=Number(key&&localStorage.getItem(key));return Number.isFinite(value)&&value>0?value:cbtFallbackLastActivity;}catch(e){return cbtFallbackLastActivity;}}
function cbtWriteLastActivity(value){cbtFallbackLastActivity=value;const key=cbtActivityKey();try{if(key)localStorage.setItem(key,String(value));}catch(e){}}
function cbtShowIdleWarning(){if(cbtWarningShown||!cbtIdleSessionUserId)return;cbtWarningShown=true;let el=document.getElementById('cbtIdleWarning');if(!el){el=document.createElement('div');el.id='cbtIdleWarning';el.setAttribute('role','alert');el.style.cssText='position:fixed;z-index:99999;left:50%;bottom:22px;transform:translateX(-50%);max-width:min(92vw,560px);padding:14px 18px;border-radius:10px;background:#7a3d00;color:#fff;font-weight:600;box-shadow:0 5px 24px #0004;text-align:center';document.body.appendChild(el);}el.textContent='You will be signed out in 1 minute due to inactivity. Move your mouse, touch the screen, or press a key to remain signed in.';}
function cbtClearIdleWarning(){const el=document.getElementById('cbtIdleWarning');if(el)el.remove();cbtWarningShown=false;}
function cbtStopIdleMonitor(){if(cbtIdleTimer)clearTimeout(cbtIdleTimer);if(cbtIdleWarningTimer)clearTimeout(cbtIdleWarningTimer);if(cbtIdleCheckTimer)clearInterval(cbtIdleCheckTimer);cbtIdleTimer=null;cbtIdleWarningTimer=null;cbtIdleCheckTimer=null;cbtIdleSessionUserId=null;cbtClearIdleWarning();}
function cbtScheduleIdleCheck(){if(cbtIdleTimer)clearTimeout(cbtIdleTimer);if(cbtIdleWarningTimer)clearTimeout(cbtIdleWarningTimer);const last=cbtReadLastActivity();if(!last){cbtWriteLastActivity(Date.now());return cbtScheduleIdleCheck();}const elapsed=Date.now()-last,remaining=CBT_IDLE_TIMEOUT_MS-elapsed;if(remaining<=0){cbtExpireIdleSession();return;}if(remaining<=CBT_IDLE_TIMEOUT_MS-CBT_IDLE_WARNING_MS)cbtShowIdleWarning();else cbtIdleWarningTimer=setTimeout(cbtShowIdleWarning,Math.max(0,CBT_IDLE_WARNING_MS-elapsed));cbtIdleTimer=setTimeout(cbtExpireIdleSession,remaining+50);}
function cbtMarkActivity(){if(!cbtIdleSessionUserId||cbtIdleLogoutInProgress)return;const now=Date.now();if(now-cbtLastActivityWrite>=1000){cbtLastActivityWrite=now;cbtWriteLastActivity(now);}cbtClearIdleWarning();cbtScheduleIdleCheck();}
async function cbtExpireIdleSession(){if(!cbtIdleSessionUserId||cbtIdleLogoutInProgress)return;if(Date.now()-cbtReadLastActivity()<CBT_IDLE_TIMEOUT_MS){cbtScheduleIdleCheck();return;}cbtIdleLogoutInProgress=true;cbtStopIdleMonitor();try{await dbClient.auth.signOut({scope:'local'});}catch(e){console.warn('Automatic sign-out encountered an error:',e?.message||e);}location.replace('index.html?reason=idle');}
function cbtCheckOnReturn(){if(!cbtIdleSessionUserId||cbtIdleLogoutInProgress)return;if(Date.now()-cbtReadLastActivity()>=CBT_IDLE_TIMEOUT_MS){cbtExpireIdleSession();return;}cbtMarkActivity();}
function cbtStartIdleMonitor(user){if(!user?.id)return;if(cbtIdleSessionUserId===user.id&&cbtIdleCheckTimer){cbtScheduleIdleCheck();return;}cbtStopIdleMonitor();cbtIdleSessionUserId=user.id;cbtIdleLogoutInProgress=false;if(!cbtReadLastActivity()){const now=Date.now();cbtWriteLastActivity(now);cbtLastActivityWrite=now;}cbtScheduleIdleCheck();cbtIdleCheckTimer=setInterval(()=>{if(Date.now()-cbtReadLastActivity()>=CBT_IDLE_TIMEOUT_MS)cbtExpireIdleSession();},CBT_IDLE_CHECK_MS);}
['pointerdown','keydown','touchstart','scroll','wheel','input','change'].forEach(type=>window.addEventListener(type,cbtMarkActivity,{capture:true,passive:true}));
window.addEventListener('pointermove',()=>{const now=Date.now();if(now-cbtLastPointerMove>1000){cbtLastPointerMove=now;cbtMarkActivity();}},{capture:true,passive:true});
window.addEventListener('focus',cbtCheckOnReturn);
document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='visible')cbtCheckOnReturn();});
window.addEventListener('pageshow',cbtCheckOnReturn);
window.addEventListener('storage',event=>{const key=cbtActivityKey();if(key&&event.key===key&&cbtIdleSessionUserId)cbtScheduleIdleCheck();});
if(dbClient?.auth?.onAuthStateChange){dbClient.auth.onAuthStateChange((event,session)=>{if(session?.user){if(event==='SIGNED_IN'){const now=Date.now();cbtIdleSessionUserId=session.user.id;cbtWriteLastActivity(now);cbtLastActivityWrite=now;}cbtStartIdleMonitor(session.user);}else{cbtStopIdleMonitor();if(event==='SIGNED_OUT'&&!cbtIdleLogoutInProgress&&!/index\.html$/i.test(location.pathname))location.replace('index.html');}});dbClient.auth.getSession().then(({data,error})=>{if(!error&&data?.session?.user)cbtStartIdleMonitor(data.session.user);}).catch(e=>console.warn('Could not initialise inactivity monitor:',e));}
