
(()=>{
 const nav=document.querySelector('.dashboard-nav'),toggle=document.querySelector('.sidebar-toggle');
 if(!nav)return;
 const links=[...nav.querySelectorAll('a[href^="#"]')];
 const close=()=>{nav.classList.remove('sidebar-open');document.body.classList.remove('sidebar-backdrop');if(toggle){toggle.setAttribute('aria-expanded','false');toggle.setAttribute('aria-label','Open navigation');}};
 if(toggle)toggle.addEventListener('click',()=>{const open=nav.classList.toggle('sidebar-open');toggle.setAttribute('aria-expanded',String(open));toggle.setAttribute('aria-label',open?'Close navigation':'Open navigation');document.body.classList.toggle('sidebar-backdrop',open);});
 const activate=()=>{const id=location.hash;links.forEach(a=>a.classList.toggle('active',a.getAttribute('href')===id));};
 links.forEach(a=>a.addEventListener('click',event=>{
   const href=a.getAttribute('href'),target=document.getElementById(href.slice(1));
   if(!target)return;
   event.preventDefault();
   links.forEach(x=>x.classList.toggle('active',x===a));
   if(location.hash!==href)history.pushState(null,'',href);
   loadStudentSectionIfNeeded(href);
   target.scrollIntoView({behavior:'smooth',block:'start'});
   close();
 }));
 document.addEventListener('click',e=>{if(document.body.classList.contains('sidebar-backdrop')&&!nav.contains(e.target)&&!toggle?.contains(e.target))close();});
 document.addEventListener('keydown',e=>{if(e.key==='Escape')close();});
 window.addEventListener('hashchange',activate);window.addEventListener('popstate',activate);
 if(location.hash)history.replaceState(null,'',location.pathname+location.search);
})();
