const CACHE='rmobil-shell-v23';
const CORE=['./','./index.html','./manifest.webmanifest'];

self.addEventListener('install',event=>{
 event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(CORE)).then(()=>self.skipWaiting()));
});

self.addEventListener('activate',event=>{
 event.waitUntil(
  caches.keys()
   .then(keys=>Promise.all(keys.filter(key=>key.startsWith('rmobil-')&&key!==CACHE).map(key=>caches.delete(key))))
   .then(()=>self.clients.claim())
 );
});

self.addEventListener('fetch',event=>{
 const request=event.request;
 if(request.method!=='GET')return;
 const url=new URL(request.url);

 // Never cache authentication, database, payment, dispatch, maps or third-party API traffic.
 if(url.origin!==self.location.origin)return;
 if(url.pathname.startsWith('/api/')||url.pathname.includes('/auth/')||url.pathname.includes('/rest/'))return;

 if(request.mode==='navigate'){
  event.respondWith((async()=>{
   try{
    const response=await fetch(request);
    if(response.ok){
     const cache=await caches.open(CACHE);
     await cache.put('./index.html',response.clone());
    }
    return response;
   }catch(error){
    const cached=await caches.match('./index.html');
    return cached||new Response('RMobil está sem conexão. Reconecte à internet para solicitar corridas, entregas ou pagamentos.',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}});
   }
  })());
  return;
 }

 // Cache only versioned/static app assets; do not cache arbitrary dynamic GET responses.
 const isStatic=/\.(?:css|js|webmanifest|png|jpg|jpeg|svg|ico|woff2?)$/i.test(url.pathname);
 if(!isStatic)return;
 event.respondWith((async()=>{
  const cache=await caches.open(CACHE);
  const cached=await cache.match(request);
  if(cached)return cached;
  try{
   const response=await fetch(request);
   if(response.ok)await cache.put(request,response.clone());
   return response;
  }catch(error){
   return new Response('',{status:504,statusText:'Offline'});
  }
 })());
});
