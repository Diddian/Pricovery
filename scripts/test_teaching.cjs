// Run the isolated-world scripts used by the teaching browser and fresh scanner.
// No site, media URL, external package or credential is needed.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const source = fs.readFileSync(process.argv[2] || 'Palladium/Views/ContentView.swift', 'utf8');
const code = name => source.split('static let ' + name + ' = #"""')[1]?.split('"""#')[0].trim();
let passed = 0;
function check(name, run) {
  run();
  console.log('PASS', name);
  passed++;
}

const rect = top => ({left:0, right:360, top, bottom:top+620, width:360, height:620});
function player(src, top=0) {
  return {
    localName:'video', currentSrc:src, readyState:4, paused:false, isConnected:true,
    getBoundingClientRect:()=>rect(top), getAttribute:()=>null,
    closest:()=>null, querySelector:()=>null, querySelectorAll:()=>[]
  };
}
function page(url='https://first.test/feed') {
  const location = new URL(url), world = {}, listeners = [];
  const doc = {
    videos:[], requests:[], cards:[], now:0,
    defaultView:{performance:{getEntriesByType:()=>doc.requests}},
    querySelector:()=>null, elementFromPoint:()=>null,
    querySelectorAll(q) {
      if (q==='video' || q==='video,img,source,a[href]') return doc.videos;
      if (q.startsWith('ytm-reel-item-renderer')) return doc.cards;
      return [];
    },
    addEventListener(name, fn, options) { listeners.push({name,fn,options}); },
    fire(name, target, args={}) {
      for (const l of listeners) {
        if (l.name===name && !l.options.signal.aborted) l.fn({target,isTrusted:true,...args});
      }
    }
  };
  const env = {
    document:doc, origin:location.origin, location, globalThis:world,
    addEventListener:doc.addEventListener, performance:{now:()=>doc.now},
    innerHeight:800, innerWidth:390, getComputedStyle:()=>({scrollSnapType:'y mandatory'})
  };
  function invoke(name, args={}) {
    const body = code(name);
    assert.ok(body, 'production script missing: '+name);
    const values = {...env,...args};
    const prefix = ['script','advanceScript'].includes(name) ? 'return ' : '';
    return new Function(...Object.keys(values),prefix+body)(...Object.values(values));
  }
  const poll = (token='lesson')=>JSON.parse(invoke('demonstrationScript',{token,stop:false}), (k,v)=>v===null?undefined:v);
  const read = ()=>JSON.parse(invoke('script'));
  const ports = ()=>listeners.filter(l=>!l.options.signal.aborted);
  const routes = adaptiveRoutes=>{
    invoke('inventory',{adaptiveRoutes});
    return world.__pricoveryAdaptive.choices;
  };
  const snapshot = ()=>JSON.parse(invoke('inventory',{trialBatch:true}));
  return {location,doc,world,invoke,poll,read,ports,routes,snapshot};
}

check('Passive observation reports content direction once and detaches on stop or page exit',()=>{
  const {poll,ports,doc,invoke,world} = page();
  const surface = {closest:()=>null};
  function swipe(x,y,target=surface) {
    doc.fire('touchstart',target,{touches:[{clientX:160,clientY:460}]});
    doc.fire('touchend',target,{changedTouches:[{clientX:160+x,clientY:460+y}]});
    return poll();
  }
  assert.deepEqual(poll(),{});
  const count = ports().length;
  assert.ok(count>0);
  assert.ok(ports().filter(l=>l.name!=='pagehide').every(l=>l.options.passive&&l.options.capture));
  for (const [x,y,move] of [[0,-200,'down'],[0,140,'up'],[-120,10,'right'],[90,22,'left']]) {
    assert.deepEqual(swipe(x,y),{move});
    assert.deepEqual(poll(),{});
  }
  assert.deepEqual(swipe(15,-7),{});
  for (const selector of ['input','form','[contenteditable]','[data-ad-slot]','[data-pricovery-hidden]','[role="dialog"]']) {
    assert.deepEqual(swipe(100,0,{closest:q=>q.includes(selector)?{}:null}),{},'ignored '+selector);
  }
  doc.fire('touchstart',surface,{touches:[{clientX:100,clientY:100}]});
  doc.fire('touchcancel',surface);
  doc.fire('touchend',surface,{changedTouches:[{clientX:100,clientY:300}]});
  assert.deepEqual(poll(),{});
  doc.fire('touchstart',surface,{touches:[{clientX:100,clientY:100}],isTrusted:false});
  doc.fire('touchend',surface,{changedTouches:[{clientX:100,clientY:300}]});
  assert.deepEqual(poll(),{});
  assert.equal(ports().length,count);
  poll('new');
  invoke('demonstrationScript',{token:'lesson',stop:true});
  assert.equal(ports().length,count,'stale cancellation removed new observers');
  invoke('demonstrationScript',{token:'new',stop:true});
  assert.equal(ports().length,0);
  assert.equal(world.__pricoveryDemo,undefined);
  assert.equal(invoke('demonstrationScript',{token:'lesson',stop:false,origin:'https://other.test'}),'');
  assert.equal(ports().length,0);
  poll();
  doc.fire('pagehide',null);
  assert.equal(ports().length,0);
});

check('Tap followed by a JS-created player pairs its cover only with the visible playing card',()=>{
  const {doc,poll} = page();
  const video = player('https://cdn.test/play.mp4'), other = player('https://cdn.test/other.mp4');
  const cover = {currentSrc:'https://cdn.test/image.jpg',naturalWidth:360,naturalHeight:640,
    closest:q=>q==='img'?cover:q.startsWith('article,')?card:null};
  const card = {contains:v=>v===video,querySelectorAll:()=>[cover]};
  const play = v=>{doc.fire('playing',v);return poll()};
  poll();
  doc.fire('click',cover);
  assert.deepEqual(play(other),{});
  assert.deepEqual(play(video),{cover:cover.currentSrc,source:video.currentSrc});
  assert.deepEqual(play(video),{});
  doc.fire('click',cover,{isTrusted:false});
  assert.deepEqual(play(video),{});
  doc.fire('click',cover);
  doc.now += 5100;
  assert.deepEqual(play(video),{});
  doc.fire('click',cover);
  video.mediaKeys = {};
  assert.deepEqual(play(video),{});
  video.mediaKeys = null;
  video.getBoundingClientRect = ()=>rect(-800);
  assert.deepEqual(play(video),{});
});

check('Repeated placeholder covers cannot pair an adjacent player or survive a swipe',()=>{
  const {doc,poll,world} = page();
  const src='https://cdn.test/default.jpg';
  function card(n) {
    const video=player('https://cdn.test/'+n+'.mp4');
    const image={naturalWidth:360,naturalHeight:640,currentSrc:src};
    const owner={contains:v=>v===video,querySelectorAll:()=>[image]};
    const nearest=q=>q.startsWith('article,')?owner:null;
    image.closest=q=>q==='img'?image:nearest(q);
    video.closest=nearest;
    video.poster=src;
    return {image,video};
  }
  const first=card(1), other=card(2);
  poll();
  doc.fire('click',first.image);
  doc.fire('playing',other.video);
  assert.deepEqual(poll(),{},'a shared poster must not override card ownership');
  doc.fire('playing',first.video);
  assert.deepEqual(poll(),{cover:src,source:first.video.currentSrc});
  doc.fire('click',first.image);
  doc.fire('touchstart',first.image,{touches:[{clientX:120,clientY:640}]});
  doc.fire('touchend',first.image,{changedTouches:[{clientX:120,clientY:120}]});
  doc.fire('playing',first.video);
  assert.deepEqual(poll(),{move:'down'});
  world.__pricoveryFields=()=>({excluded:n=>n===first.image});
  doc.fire('click',first.image);
  doc.fire('playing',first.video);
  assert.deepEqual(poll(),{});
  world.__pricoveryFields=null;
  doc.fire('click',first.image);
  poll('different lesson');
  doc.fire('playing',first.video);
  assert.deepEqual(poll('different lesson'),{});
});

check('Portable methods rank the current site’s player without replaying an earlier URL',()=>{
  const p = page();
  const {doc,invoke,read,world,location,routes} = p;
  const old = 'https://one.test/a.mp4?token=old';
  doc.videos=[player(old)];
  assert.equal(routes(['player'])[0].url,old);
  location.href='https://second.test/listing';
  doc.videos=[];
  assert.deepEqual(read().items,[]);
  assert.equal(invoke('inventory',{adaptiveRoutes:['player']}),'');
  assert.equal(world.__pricoveryAdaptive.choices[0].url,old,'foreign invocation must not change state');
  const fresh = page(location.href);
  const active = player('https://second-cdn.test/active.mp4');
  fresh.doc.videos=[player('https://second-cdn.test/next.mp4',900),active];
  fresh.routes(['player']);
  assert.equal(fresh.read().items[0].url,active.currentSrc);
  assert.ok(fresh.read().items.every(i=>i.url.startsWith('https://second-cdn.test/')));
  fresh.invoke('applyRules',{hidden:[],media:''});
  assert.equal(fresh.world.__pricoveryAdaptive,null);
});

check('Blocked advertisements stay out of both adaptive and generic results',()=>{
  const {doc,routes,read} = page();
  const ad=player('https://cdn.test/promotion.mp4');
  ad.closest=q=>q.includes('[data-ad-slot]')?{}:null;
  const regular=player('https://cdn.test/other.mp4');
  doc.videos=[ad,regular];
  doc.requests=[{name:ad.currentSrc,initiatorType:'video'}];
  assert.deepEqual(routes(['player','request']).map(c=>c.url),[regular.currentSrc]);
  assert.deepEqual(read().items.map(i=>i.url),[regular.currentSrc]);
});

check('Adaptive media requests require an opaque playing video and reject protected or unsafe evidence',()=>{
  const {doc,routes,read} = page();
  const media = player('blob:https://first.test/player');
  doc.videos=[media];
  doc.requests=['https://cdn.test/preview.mp4','https://cdn.test/v.mp4?range=123',
    'https://cdn.test/ads/spot.mp4','https://127.0.0.1/x.mp4','https://private.local/x.mp4',
    'https://bad:pass@cdn.test/x.mp4','https://cdn.test/part.m4s'].map(name=>({name}));
  const valid='https://cdn.test/playlist?id=6';
  doc.requests.push({name:valid,contentType:'application/vnd.apple.mpegurl'});
  media.paused=true;
  assert.deepEqual(routes(['request']),[]);
  media.paused=false;
  media.mediaKeys={};
  assert.deepEqual(routes(['request']),[]);
  media.mediaKeys=null;
  assert.deepEqual(routes(['request']).map(c=>c.url),[valid]);
  assert.deepEqual(read().items.map(i=>i.url),[valid]);
});

check('Resolving an opaque player only follows a same-origin post, with tracking stripped',()=>{
  const {doc,routes,read} = page();
  const v=player('blob:https://first.test/player');
  let link='https://unrelated.test/watch?v=wrong';
  v.getAttribute=k=>k==='data-permalink'?link:null;
  doc.videos=[v];
  assert.deepEqual(routes(['post']),[]);
  link='https://first.test/watch?v=42&token=old';
  const expected='https://first.test/watch?v=42';
  assert.deepEqual(routes(['post']).map(c=>c.url),[expected]);
  assert.ok(read().items.some(i=>i.url===expected && i.postLink===expected && i.linkedVideo));
});

check('Fifty Shorts transitions keep one active ID despite offscreen playback and stale poster art',()=>{
  const {doc,location,snapshot,invoke,read} = page('https://m.youtube.com/shorts/');
  const id = i=>'clip_'+String(i).padStart(6,'0');
  const link = i=>location.origin+'/shorts/'+id(i);
  const poster = i=>'https://i.ytimg.com/vi/'+id(i)+'/hqdefault.jpg';
  function slot(top) {
    const v=player('blob:https://m.youtube.com/slot',top);
    const card={
      getAttribute:k=>k==='video-id'?v.key:null,
      querySelector:q=>q==='img,video[poster]'?v:null,closest:()=>null
    };
    v.closest=q=>q.includes('ytd-reel-video-renderer')?card:null;
    doc.videos.push(v);
    doc.cards.push(card);
    return v;
  }
  const previous=slot(-820), active=slot(0), next=slot(860);
  next.paused=true;
  for(let turn=1;turn<=50;turn++){
    previous.key=id(turn-1);
    active.key=id(turn);
    next.key=id(turn+1);
    active.poster=poster(900+turn);
    location.href=link(turn)+'?feature=share';
    const current=snapshot().rows.filter(r=>r.playing);
    assert.deepEqual(current.map(r=>r.url),[link(turn)]);
    assert.ok(current[0].method.startsWith('resource:post:resolve:'));
    invoke('inventory',{autoPosts:true});
    invoke('continuationScript',{action:'read',direction:'auto',route:'shorts/*',idKey:''});
    const rows=read().items;
    assert.equal(rows[0].url,link(turn));
    assert.equal(rows[0].thumbnail,poster(turn));
    assert.ok(rows.every(i=>i.linkedVideo && i.postLink===i.url && [link(turn-1),link(turn),link(turn+1)].includes(i.url)));
  }
  active.key=null;
  assert.deepEqual(snapshot().rows.filter(r=>r.playing).map(r=>r.url),[link(50)]);
});

check('Fresh virtualized reel advances through sixty demonstrated posts and returns only new clips',()=>{
  function reel() {
    const p=page();
    const media=player('');
    let n=1;
    const set=()=>{media.currentSrc='https://media.test/'+n+'.mp4'};
    set();
    p.doc.videos=[media];
    p.doc.scrollingElement={
      clientHeight:800,scrollHeight:800*66,scrollTop:0,
      scrollBy({top}){this.scrollTop+=top;n++;set()}
    };
    return p;
  }
  const manual=reel(), demos=new Set();
  for(let n=1;n<=60;n++){
    demos.add(manual.snapshot().rows.find(r=>r.playing).url);
    manual.doc.scrollingElement.scrollBy({top:800});
  }
  assert.equal(demos.size,60);
  const fresh=reel();
  fresh.world.__pricoveryExclude=demos;
  const results=[];
  for(let n=1;n<=66;n++){
    const items=fresh.read().items;
    if(n<=60)assert.deepEqual(items,[]);
    else results.push(...items.map(r=>r.url));
    assert.equal(fresh.invoke('advanceScript',{reverseStep:false}),n<66);
  }
  assert.deepEqual(results,[61,62,63,64,65,66].map(i=>'https://media.test/'+i+'.mp4'));
});
console.log(passed+' teaching checks passed');
