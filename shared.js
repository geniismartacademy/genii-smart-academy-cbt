const $=id=>document.getElementById(id);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const gradeLabel=n=>({0:'Incorrect',1:'Very Poor',2:'Poor',3:'Poor',4:'Fair',5:'Average',6:'Good',7:'Very Good',8:'Excellent',9:'Excellent',10:'Outstanding'}[Number(n)]||'Not marked');
function msg(id,text,error=false){const e=$(id);if(e){e.textContent=text;e.className=error?'msg error':'msg';}}
async function currentProfile(){const {data:{user},error}=await dbClient.auth.getUser();if(error||!user)return null;const {data,error:e}=await dbClient.from('profiles').select('*').eq('id',user.id).maybeSingle();if(e)throw e;if(!data||!data.is_active)throw new Error('Your account is inactive or has no profile. Contact the administrator.');return data;}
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
