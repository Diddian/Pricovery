const fs = require('node:fs');
const assert = require('node:assert/strict');
const source = fs.readFileSync('Palladium/Views/ContentView.swift', 'utf8');
const body = source.split('static let script = #"""')[1].split('"""#')[0];
const scan = new Function("document","location","return " + body.trim());
const anchor = (path,title='',img=null) => ({href:new URL(path,'https://video.example').href,textContent:title,getAttribute:()=>null,querySelector:q=>q==='img'?img:null});
const doc = (links=[],videos=[])=>({querySelector:()=>null,querySelectorAll:s=>s==='a[href]'?links:s==='video'?videos:[]});
function run(...args){return JSON.parse(scan(doc(...args),{href:'https://video.example/'}))}
const links = Array.from({length:60},(_,i)=>anchor('/watch?v='+i));
links.push(anchor('/shorts/ABC'),anchor('/shorts/ABC'),anchor('/reels/','Reels'),anchor('https://elsewhere.example/reels/','Reels'),anchor('/delete/clips','Clips'),anchor('javascript:void(0)'));
let r=run(links);
assert.equal(r.items.length,40);
assert.equal(r.items[0].url,'https://video.example/shorts/ABC');
assert.equal(r.items.filter(x=>x.url.endsWith('ABC')).length,1);
assert.deepEqual(r.directories.map(x=>x.url),['https://video.example/reels/']);
const video=(w,h)=>({videoWidth:w,videoHeight:h,currentSrc:'https://cdn.example/'+w+'.mp4',closest:()=>null});
r=run([], [video(1920,1080),video(720,1280)]);
assert.deepEqual(r.items.map(x=>x.width),[720,1920]);
assert.equal(r.items[0].kind,'directVideo');
r=run([anchor('/watch?v=1','',{naturalWidth:360,naturalHeight:640}),anchor('/news','news'),anchor('/explore','短影音')]);
assert.equal(r.items.length,1);
assert.equal(r.items[0].portraitHint,true);
assert.equal(r.directories[0].name,'短影音');
assert.equal(run().items.length,0);
console.log("Passed scanner tests for portrait priority, fallback, limits, same-origin navigation, deduplication and multilingual labels.");

const policy = source.split('static let overlayPolicy = #"""')[1].split('"""#')[0];
const examine = new Function('document','location','getComputedStyle','return ' + policy.trim());
function decision(hostname,text,label,opts={}) {
  let clicks=0,hidden=false;
  const button={innerText:label, disabled:false,form:opts.form,getAttribute:()=>null,
    getClientRects:()=>[1],click:()=>clicks++};
  const box={innerText:text, getClientRects:()=>[1], getAttribute:()=>null,
    querySelector:()=>opts.sensitive||null,querySelectorAll:()=>[button],
    style:{setProperty:()=>{hidden=true}},matches:s=>s.includes(opts.site||'NEVER')};
  const document={querySelectorAll:()=>[box],querySelector:()=>null};
  const result=examine(document,{hostname},()=>({visibility:'visible',display:'block',opacity:'1'}));
  return [result,clicks,hidden];
}
for(const label of ['Reject all','Alle ablehnen','拒絕全部','Refuser tout'])
  assert.deepEqual(decision('example.org','Optional cookies',label),[1,1,false]);
for(const label of ['Accept all','Agree','Buy now','Reject all and subscribe'])
  assert.deepEqual(decision('example.org','We use cookies',label),[2,0,false]);
for(const text of ['Verify your age','Altersprüfung','年齡驗證','Are you 18 or older?','Sign in to continue','CAPTCHA','Paywall'])
  assert.deepEqual(decision('example.org',text+' cookies','Reject all'),[3,0,false]);
assert.deepEqual(decision('example.org','Newsletter','Close'),[4,0,true]);
assert.deepEqual(decision('example.org','Cookies','Reject all',{sensitive:true}),[3,0,false]);
assert.deepEqual(decision('example.org','Cookies','Reject all',{form:true}),[2,0,false]);
for(const [host,site] of [['youtube.com','ytm-mealbar-renderer'],['tiktok.com','app-download'],['reddit.com','xpromo'],['instagram.com','app-banner'],['facebook.com','app-banner']]) {
  assert.deepEqual(decision('www.'+host,'Try now','Close',{site}),[4,0,true]);
  assert.deepEqual(decision(host+'.example.org','Try now','Close',{site}),[0,0,false]);
  assert.deepEqual(decision(host,'Verify your age','Close',{site}),[3,0,false]);
}
console.log('Passed consent, promotion, host boundary and manual gates tests.');
const shorts = JSON.parse(scan(doc(),{href:'https://m.youtube.com/shorts/abcdEFG1234'}));
assert.equal(shorts.items[0]?.url,'https://m.youtube.com/shorts/abcdEFG1234');
assert.equal(shorts.items[0]?.portraitHint,true);
assert.equal(JSON.parse(scan(doc(),{href:'https://m.youtube.com/shorts/'})).items.length,0);
const late=doc();
late.querySelector=s=>s==='link[rel="canonical"]'?{href:'https://video.example/reel/123'}:null;
assert.equal(JSON.parse(scan(late,{href:'https://video.example/reels/'})).items[0]?.url,'https://video.example/reel/123');
console.log('Passed single-media permalink and directory separation checks.');
const schemaPage = doc();
schemaPage.querySelectorAll = selector => selector.includes('ld+json') ? [
  {textContent:'broken'},
  {textContent:JSON.stringify({'@graph':[
    {'@type':'VideoObject',contentUrl:'/assets/stream?file=7',name:'Portrait',width:720,height:1280},
    {'@type':'ImageObject',contentUrl:'/photos/img.webp',name:'Photo'},
    {'@type':'VideoObject',contentUrl:'javascript:void(0)'},
    {'@type':'Article',contentUrl:'/not-media'}
  ]})}
] : [];
for (const host of ['science.example','photos.example.net','unknown.test']) {
  const page=JSON.parse(scan(schemaPage,{href:'https://'+host+'/topic/'}));
  assert.deepEqual(page.items.map(v=>v.kind),['directVideo','image']);
  assert.equal(page.items[0].url,'https://'+host+'/assets/stream?file=7');
}
const lazy = {currentSrc:'blob:https://video.example/id',videoWidth:0,videoHeight:0,closest:()=>null,
  getAttribute:k=>k==='data-src'?'/movie.m3u8':null,querySelector:()=>null};
assert.equal(run([], [lazy]).items[0].url,'https://video.example/movie.m3u8');
console.log('Passed cross-site structured and lazy media cases.');

// A normal article gallery needs no domain adapter. Do not promote small icons.
const picture = (src,w,h) => ({localName:'img',src, naturalWidth:w,naturalHeight:h, closest:q=>q==='figure,article,main,picture'?{}:null,
  getClientRects:()=>[1],getAttribute:()=>null});
const gallery=doc();
const photos=[picture('/full.webp',800,1600),picture('/logo.png',80,70)];
gallery.querySelectorAll=q=>q==='img'?photos:[];
const rendered=(d,h='https://art.example/')=>JSON.parse(scan(d,{href:h})).items;
assert.deepEqual(rendered(gallery).filter(x=>x.mediaEvidence).map(x=>x.url),['https://art.example/full.webp']);
const lesson=doc();
const cards=[picture('/one',120,150),picture('/two',120,150)];
globalThis.__pricoveryMedia='body>main:nth-of-type(1)>article>img:nth-of-type(1)';
lesson.querySelectorAll=q=>q===globalThis.__pricoveryMedia?cards:[];
assert.deepEqual(rendered(lesson).filter(x=>x.taught).map(x=>x.url),['https://art.example/one','https://art.example/two']);
delete globalThis.__pricoveryMedia;
const manifest=doc();
manifest.defaultView={performance:{getEntriesByType:()=>[{name:'https://cdn.example/current.m3u8?exp=1',initiatorType:'video'},
 {name:'https://ads.example/banner.mp4',initiatorType:'img'},{name:'data:image/png,abc',initiatorType:'video'}]}};
manifest.querySelectorAll=q=>q==='video'?[{...lazy,getAttribute:()=>null}]:[];
assert.deepEqual(rendered(manifest).filter(x=>x.kind==='directVideo').map(x=>x.url),['https://cdn.example/current.m3u8?exp=1']);
console.log('Passed article images, repeatable media hints and native playlist detection.');

{
const read = name=> source.split('static let '+name+' = #"""')[1].split('"""#')[0];
function element(localName,parentElement=null,previousElementSibling=null) {
 const node={localName,parentElement,previousElementSibling,getBoundingClientRect:()=>({height:80}),querySelector:()=>null,
   style:{setProperty:(name,value)=>node[name]=value},setAttribute:key=>{node[key]=true},matches:()=>false,closest:q=>q==='img,video,a[href]'||q==='video,img,a[href]'?node:null};
 return node;
}
const body=element("body"),main=element("main",body),art=element("article",main),art2=element("article",main,art),a=element("a",art),a2=element("a",art2),ad=element('div',body);
const media='body>main:nth-of-type(1)>article>a:nth-of-type(1)';
let hit=a,observer;
const doc={body,documentElement:{},elementFromPoint:()=>hit,elementsFromPoint:()=>[hit],querySelectorAll:s=>s===media?[a,a2]:[],querySelector:s=>s==='body>div:nth-of-type(1)'?ad:null};
const site='https://media.example';
const pick=(isMedia,origin=site)=>new Function("document","window","location","px","py","media","origin","innerWidth","innerHeight",read('picker'))(doc,{}, {origin:site},.05,.05,isMedia,origin,390,844);
assert.equal(pick(true,'https://different.example'),'');
assert.equal(pick(true),media);
hit=a2;
assert.equal(pick(true),media);
hit=ad;
const rule=pick(false);
assert.equal(rule,'body>div:nth-of-type(1)');
const child=element("span",ad);
hit=child;
const sub=pick(false);
child.isConnected=ad.isConnected=true;
child.matches=path=>path===sub;
ad.matches=path=>path===rule;
ad.getBoundingClientRect=()=>({left:10,top:15,height:200,width:250});
child.getBoundingClientRect=()=>({left:25,top:30,height:40,width:50});
const rects=(where=site)=>new Function("document","window","location","origin","selector","media","innerWidth","innerHeight","getComputedStyle",read("targetBox"))(doc,{},{origin:site},where,sub,false,390,844,()=>({position:"static"}));
const boxes=JSON.parse(rects());
assert.deepEqual(boxes.map(b=>b.selector),[sub,rule]);
assert.equal(boxes[1].width,250/390);
assert.equal(rects("https://other.example"),"");
child.isConnected=false;
assert.equal(rects(),"");
assert(!ad.display,"targeting must not hide anything before confirmation");
console.log("PASS child and parent outlines, stale target, host boundary and no hide until confirmation.");
hit={closest:()=>true};
assert.equal(pick(true),'');
class Observer{constructor(f){observer=f} observe(){} disconnect(){}}
const apply=origin=>new Function("document","location","origin","hidden","media","MutationObserver","innerHeight",read('applyRules'))(doc,{origin:site},origin,[rule],media,Observer,844);
assert.equal(apply("https://fake.example"),false);
assert(!ad.display);
assert.equal(apply(site),true);
assert.equal(ad.display,'none');
assert.equal(globalThis.__pricoveryMedia,media);
ad.display='block';
observer();
setTimeout(()=>{assert.equal(ad.display,'none'); console.log("PASS selector generalization across two cards, protected prompt, host boundary, exact hide and dynamic hide reapplication.");},250);
}

// Reused DOM nodes must produce a separate stable entry for each actual stream.
{
  const v=video(720,1280);
  v.currentSrc='blob:https://video.example/temp';
  assert.equal(run([], [v]).items.length,0,'a shared feed address is not a clip');
  const originals=[];
  for(const key of [1,2,3,'commercial',4,5]){
    v.currentSrc='https://cdn.example/'+key+'.mp4';
    v.closest=q=>key==='commercial' && q.includes('data-ad-slot')?{}:null;
    originals.push(...run([], [v]).items.map(x=>x.url));
  }
  assert.deepEqual(originals,[1,2,3,4,5].map(x=>'https://cdn.example/'+x+'.mp4'));
  const long=Array.from({length:85},(_,i)=>anchor('/reel/'+i));
  globalThis.__pricoveryExclude=new Set(long.slice(0,40).map(x=>x.href));
  assert.equal(run(long).items[0].url,long[40].href);
  delete globalThis.__pricoveryExclude;
  const nested={scrollHeight:6400,clientHeight:800,scrollTop:0,parentElement:null,
    scrollBy({top}){this.scrollTop=Math.min(5600,this.scrollTop+top)}};
  const item={parentElement:nested};
  const win={scrollHeight:800,clientHeight:800,scrollTop:0};
  const fixture={scrollingElement:win,documentElement:win,
    querySelector:()=>null,querySelectorAll:()=>[item],elementFromPoint:()=>item};
  const step = new Function('document','innerWidth','innerHeight','getComputedStyle',
    'return '+source.split('static let advanceScript = #"""')[1].split('"""#')[0].trim());
  for(let n=0;n<6;n++) assert.equal(step(fixture,390,800,()=>({overflowY:"auto",scrollSnapType:"y mandatory"})),true);
  assert.equal(nested.scrollTop,4800);
  console.log('Passed recycled node, ad gap, 40+ results and nested swipe list checks.');
}

// Short is not a classification. A looping hover tile and its hover cache
// are one link to the requested media, even when the tile was taught.
{
    const destination=anchor('/watch/42','Watch the lecture');
    const src="https://cdn.example/hover.mp4";
    const movie={...video(720,1280),localName:'video',currentSrc:src,muted:true,loop:true,
      closest:s=>s==='a[href]'?destination:null,querySelector:()=>null,getAttribute:()=>null};
    const listing=doc([destination],[movie]);
    listing.defaultView={performance:{getEntriesByType:()=>[{name:src,initiatorType:"video"}]}};
    const query=listing.querySelectorAll;
    listing.querySelectorAll=s=>s==="tile"?[movie]:s.includes("video source")?[{src,closest:()=>movie, getAttribute:()=>null}]:query(s);
    globalThis.__pricoveryMedia='tile';
    const items=rendered(listing,'https://video.example/popular/');
    assert.deepEqual(items.map(x=>x.url),[destination.href]);
    assert(items[0].linkedVideo && items[0].taught && items[0].previewURLs.includes(src));
    delete globalThis.__pricoveryMedia;
    const tiny={...video(640,960),localName:'video',duration:1,muted:true,loop:true};
    assert.equal(run([], [tiny]).items[0].url,tiny.currentSrc);
    const next=anchor('/opaque/7');
    const sibling={...video(900,1300),localName:'video',parentElement:{localName:'div',querySelectorAll:q=>q==='a[href]'?[next]:[]}};
    globalThis.__pricoveryMode='linked';
    assert.deepEqual(run([],[sibling]).items.map(x=>x.url),[next.href]);
    globalThis.__pricoveryDetail=true;
    assert.equal(run([],[tiny]).items[0].url,tiny.currentSrc);
    delete globalThis.__pricoveryDetail;
    for(const bad of ['/logout','/delete/42','https://outside.example/watch/5','/']) {
       const untrusted={...movie,closest:q=>q==='a[href]'?anchor(bad):null};
       assert.equal(run([],[untrusted]).items.length,0);
    }
    const pic={...picture('/thumb.jpg',400,800),closest:s=>s==='a[href]'?next:null};
    const grid=doc([next]); const saved=grid.querySelectorAll;
    grid.querySelectorAll=q=>q==='img'?[pic]:saved(q);
    assert.deepEqual(rendered(grid,'https://video.example/browse').map(x=>x.url),[next.href]);
    globalThis.__pricoveryMode='inline';
    assert.equal(run([],[movie]).items[0].url,src);
    delete globalThis.__pricoveryMode;
    console.log("PASS full video behind hover tile, taught link, sibling, thumbnail, unsafe links, short standalone media and inline override.");
}

