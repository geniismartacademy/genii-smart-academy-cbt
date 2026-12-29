
(()=>{
 const nav=document.getElementById('dashboardSidebar');
 if(!nav)return;
 const links=[...nav.querySelectorAll('a[href^="#"]')];
 const sections=links.map(a=>({a,section:document.getElementById(decodeURIComponent(a.getAttribute('href').slice(1)))})).filter(x=>x.section);
 const examPanel=document.getElementById('examPanel');
 function show(target,link){
  sections.forEach(({a,section})=>{
   const active=section===target;
   section.hidden=!active;
   section.setAttribute('aria-hidden',String(!active));
   a.classList.toggle('active',active);
   if(active)a.setAttribute('aria-current','page');else a.removeAttribute('aria-current');
  });
  if(examPanel)examPanel.hidden=true;
  if(target){target.scrollIntoView({behavior:'smooth',block:'start'});}
 }
 // A clean dashboard on login: no section selected or occupying space.
 sections.forEach(({section,a})=>{section.hidden=true;section.setAttribute('aria-hidden','true');a.classList.remove('active');a.removeAttribute('aria-current');});
 if(examPanel)examPanel.hidden=true;
 links.forEach(a=>a.addEventListener('click',e=>{
  const id=decodeURIComponent(a.getAttribute('href').slice(1));
  const target=document.getElementById(id);
  if(!target)return;
  e.preventDefault();
  show(target,a);
  // Trigger existing lazy loaders without relying on a URL hash.
  const hash='#'+id;
  if(location.hash!==hash)history.replaceState(null,'',hash);
  a.dispatchEvent(new CustomEvent('dashboardsectionopen',{bubbles:false}));
  if(window.matchMedia('(max-width: 900px)').matches){nav.classList.remove('sidebar-open');document.body.classList.remove('sidebar-backdrop');const t=document.querySelector('.sidebar-toggle');if(t){t.setAttribute('aria-expanded','false');t.setAttribute('aria-label','Open navigation');}}
 }));
 // Existing lazy loaders listen for click; they remain in place. Reset the hash so reload never opens a section.
 if(location.hash)history.replaceState(null,'',location.pathname+location.search);
})();
