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


// Refill must prefer the actual feed, report why a page was exhausted and
// only follow an explicit, same-origin next-page link.
{
  const area={clientHeight:720,scrollHeight:2200,scrollTop:0,scrollBy({top}){this.scrollTop+=top}};
  const advert={...area,scrollTop:0};
  const page={clientHeight:800,scrollHeight:800,scrollTop:0};
  globalThis.__pricoveryMedia='taught';
  const d={documentElement:page,scrollingElement:page,
      elementFromPoint:()=>({parentElement:advert}),
      querySelectorAll:q=>q==='taught'?[{parentElement:area}]:[]};
  const move=new Function('document','innerWidth','innerHeight','getComputedStyle',
     'return '+source.split('static let advanceScript = #"""')[1].split('"""#')[0].trim());
  assert.equal(move(d,390,800,()=>({overflowY:"auto",scrollSnapType:"y mandatory"})),true);
  assert.equal(area.scrollTop,720,"a centered ad must not steal the scroll from the taught list");
  assert.equal(advert.scrollTop,0);
  delete globalThis.__pricoveryMedia;
  const step = new Function("document","location","return "+source.split('static let nextPageScript = #"""')[1].split('"""#')[0].trim());
  const next=href=>step({querySelectorAll:()=>[{href,closest:()=>null,hasAttribute:()=>false,getAttribute:()=>null}]},{href:"https://site.example/feed?page=1"});
  assert.equal(next('?page=2'),'https://site.example/feed?page=2');
  for(const href of ['#top','https://outside.example/2','http://site.example/2','/logout','/remove?id=2','/auth?token=abc','/watch?v=7','https://a:b@site.example/2','javascript:alert(1)']){
     assert.equal(next(href),'','reject '+href);
  }
  const ad={...video(720,1280),closest:q=>q.includes('data-ad-slot')?{}:null};
  const mixed=run([], [ad,video(480,854)]);
  assert.equal(mixed.adCount,1);
  assert.equal(mixed.items.length,1);
  assert.equal(mixed.matched,0);
  console.log('PASS taught list wins over ad scroller, bounded pagination and redacted reason counts.');
}


// Build 10. Run the exact scripts passed to WebKit against a covered player.
{
  const inventory = source.split('static let inventory = #"""')[1].split('"""#')[0];
  const inspect = new Function('document','location','origin','innerWidth','innerHeight',inventory);
  const target = new Function('document','location','origin','window','innerWidth','innerHeight','px','py','media','targetDepth','evidenceIndex',
    source.split('static let picker = #"""')[1].split('"""#')[0]);
  const loc={origin:'https://site.example',href:'https://site.example/post/42?session=testsecret'};
  const body={localName:'body'};
  const rect=()=>({left:30,top:60,right:280,bottom:540,width:250,height:480});
  const overlay={localName:'div',isConnected:true,closest:()=>({}),getBoundingClientRect:rect};
  const item={localName:'video',currentSrc:'https://cdn.example/private/456.mp4?token=testsecret',
    poster:'https://cdn.example/private/456.jpg',isConnected:true,parentElement:body,
    getBoundingClientRect:rect,querySelector:()=>null,getAttribute:()=>null,closest:q=>q==='video,img,a[href]'?item:null};
  const ad={...item,localName:'aside',currentSrc:'',closest:q=>q.includes('data-ad-unit')?{}:null};
  const d={body,elementFromPoint:()=>overlay,elementsFromPoint:()=>[overlay,item],
    querySelectorAll:q=>q==='video'?[item]:q.startsWith('[data-ad]')?[ad]:[],
    defaultView:{performance:{getEntriesByType:()=>[{name:'https://cdn.example/private/master.m3u8?sig=testsecret'}]}}};
  const read=()=>JSON.parse(inspect(d,loc,loc.origin,390,800));
  const select=(index,media)=>target(d,loc,loc.origin,{},390,800,195/390,300/800,media,0,index);
  const rows=read();
  assert.equal(rows.length,4);
  assert.deepEqual(rows.map(x=>x.kind),['Poster','Video','Marked ad','Media request']);
  assert.ok(rows[1].covered && rows[1].inView && !rows[1].changed);
  assert.equal(rows[1].via,'video.currentSrc');
  assert.equal(rows[3].format,'m3u8');
  assert.doesNotMatch(JSON.stringify(rows),/testsecret|private|456|token=|sig=/);
  assert.doesNotMatch(inventory,/fetch\(|\.click\(|\.submit\(|\.style\b|document\.cookie|\.innerText|localStorage|XMLHttpRequest/);
  assert.equal(inspect(d,loc,'https://other.example',390,800),'');
  assert.equal(select(1,true),'body>video:nth-of-type(1)');
  assert.equal(select(2,false),'body>aside:nth-of-type(1)');
  assert.equal(select(-1,false),'','a protected top layer cannot be hidden');
  assert.equal(read().some(x=>x.changed),false);
  item.currentSrc='https://cdn.example/private/789.mp4?token=testsecret';
  assert.equal(select(1,true),'','stale player selection after JS reuse must fail');
  assert.equal(read()[1].changed,true);
  item.isConnected=false;
  assert.equal(select(1,true),'');
  const disabled=new Function('document','location','getComputedStyle','filterEnabled','return '+policy.trim());
  const dialog={innerText:'Verify your age',getClientRects:()=>[1],querySelector:()=>null,matches:()=>false};
  const withPrompt={querySelectorAll:()=>[dialog],querySelector:()=>null};
  assert.equal(disabled(withPrompt,{hostname:'site.example'},()=>({}),false),3);
  dialog.innerText='Newsletter';
  assert.equal(disabled(withPrompt,{hostname:'site.example'},()=>({}),false),0);
  delete globalThis.__pricoveryEvidenceTargets;
  delete globalThis.__pricoveryEvidence;
  delete globalThis.__pricoveryTarget;
  console.log('PASS covered video, request, poster and ad attribution, isolation, redaction, stale target and manual prompts.');
}
{
  const gif=picture('/walk.gif',600,450),shot=picture('/full.webp',800,1600);
  const lazy={...picture('/blank.jpg',0,0),getAttribute:q=>q==='data-src'?'/bird.gif':null};
  const page=doc();
  page.querySelectorAll=q=>q==='img'?[gif,shot,lazy]:[];
  for(const mode of ['auto','linked']){
    globalThis.__pricoveryMode=mode;
    assert.deepEqual(rendered(page).filter(x=>x.mediaEvidence).map(x=>x.url),
      ['https://art.example/walk.gif','https://art.example/full.webp','https://art.example/bird.gif']);
  }
  globalThis.__pricoveryMode='auto';
  const thumb={...picture('/poster.jpg',720,1280),getAttribute:q=>q==='data-video-src'?'/film.mp4':null};
  globalThis.__pricoveryMedia='.poster';
  page.querySelectorAll=q=>q==='img'||q==='.poster'?[thumb]:[];
  page.querySelector=q=>q==='meta[name="keywords"]'?{content:'default site keywords'}:null;
  assert.deepEqual(rendered(page).map(x=>[x.kind,x.url,x.tags]),[['directVideo','https://art.example/film.mp4',[]]]);
  page.querySelectorAll=q=>q==='video'?[{...thumb,localName:'video',currentSrc:'/film.mp4'}]:[];
  assert.deepEqual(rendered(page).map(x=>[x.kind,x.url]),[['directVideo','https://art.example/film.mp4']]);
  delete globalThis.__pricoveryMedia;
  delete globalThis.__pricoveryMode;
  console.log('PASS mixed images, linked mode, lazy GIF, placeholder to full video and clean keywords.');
}

// Preflight uses the production scanner in an isolated scope. It must not
// leave an unconfirmed selector active in the lesson or modify page state.
{
  const open='let wrapper = """';
  const block=source.split('private func previewSelection(')[1].split(open)[1].split('"""')[0];
  const wrapper=block.replace(/\\\(PortraitScanner\.script\.trimmingCharacters\(in:\.whitespacesAndNewlines\)\)/,()=>body.trim());
  const simulate=new Function('document','location','origin','selector','mode',wrapper);
  const old=globalThis.__pricoveryMedia='old-rule';
  globalThis.__pricoveryMode='inline';
  const loc={href:'https://art.example/',origin:'https://art.example'};
  const d=doc();
  d.querySelectorAll=q=>q==='.gallery'?[picture('/one.jpg',600,450),picture('/two.jpg',720,1640)]:[];
  assert.equal(simulate(d,loc,loc.origin,'.gallery','auto'),2);
  assert.equal(simulate(d,loc,loc.origin,'.removed','auto'),0);
  assert.equal(simulate(d,loc,'https://different.example','.gallery','auto'),-1);
  assert.equal(globalThis.__pricoveryMedia,old);
  assert.equal(globalThis.__pricoveryMode,'inline');
  delete globalThis.__pricoveryMode;
  delete globalThis.__pricoveryMedia;
  console.log('PASS saved rule preserved during preview, two independent examples and wrong-origin refusal.');
}

// Expensive URL work must be local to a single DOM snapshot. The feed can
// reuse exactly the same video element for a new post after a swipe.
{
  let parses=0,photos=0,adChecks=0;
  class MeasuredURL extends URL { constructor(...args){ super(...args); parses++; } }
  const measure=new Function("document","location","URL","return "+body.trim());
  const clip={...video(720,1280),localName:'video',src:'https://cdn.example/720.mp4',
    closest:q=>{if(q.includes('data-ad-slot'))adChecks++;return null}};
  const page=doc();
  page.querySelectorAll=q=>{if(q==='img')photos++;return q==='video,img,source,a[href]'||q==='video'?[clip]:[]};
  const once=()=>JSON.parse(measure(page,{href:'https://video.example/'},MeasuredURL));
  assert.equal(once().items[0].url,clip.src);
  assert.deepEqual({photos,adChecks,parses},{photos:1,adChecks:1,parses:2});
  clip.currentSrc=clip.src='https://cdn.example/second.mp4';
  assert.equal(once().items[0].url,clip.src);
  console.log('PASS one image query, one ad lookup and two URL parses, no stale result after slot reuse.');
}
{
  const d=doc(),a=anchor('/originals/42.webp');
  const img={...picture('/small.jpg',720,1000),closest:q=>q==='a[href]'?a:null};
  d.querySelectorAll=q=>q==='img'?[img]:[];
  const result=()=>JSON.parse(scan(d,{href:'https://video.example/'}));
  assert.equal(result().items[0].url,a.href);
  assert.equal(result().needsVisualCheck,false);
  img.closest=()=>null;
  assert.equal(result().needsVisualCheck,true);
  img.closest=q=>q.includes('video-poster')?{}:null;
  assert.equal(result().needsVisualCheck,true);
  assert.equal(result().items.length,0);
  img.getAttribute=k=>k==='data-video-src'?'/full.mp4':null;
  assert.equal(result().needsVisualCheck,false);
  assert.equal(result().items[0].url,'https://video.example/full.mp4');
  console.log('PASS full photo skips settle, ambiguous poster waits, newly exposed full video replaces it.');
}
{
  const parent={querySelector:q=>q.includes('author')?{textContent:'@evil_and_based'}:q.includes('description')?{textContent:'full caption'}:null};
  const card=anchor('/watch/22');
  const teaser={...video(480,720),localName:'video',currentSrc:'/hover/22.mp4',
      closest:q=>q==='a[href]'?card:q.startsWith('article,')?parent:q.includes('data-live')?{}:null};
  const item=run([card],[teaser]).items[0];
  assert.deepEqual([item.url,item.creator,item.caption,item.live], [card.href,'@evil_and_based','full caption',true]);
  assert.deepEqual(item.previewURLs,['https://video.example/hover/22.mp4']);
  console.log('PASS card-level creator, live flag and caption survive full-link resolution.');
}
{
  const page=doc(), group={}, parent={};
  const children=[1,2,3].map(i=>({...picture('/child'+i+'.jpg',720,1100),
    closest:q=>q.includes('aria-roledescription')?group:q.startsWith('article,')?parent:null}));
  page.querySelectorAll=q=>q==='img'?children:[];
  const items=rendered(page);
  assert.equal(items.length,1);
  assert.equal(items[0].gallery.length,3);
  const mark=source.split('private func remember(_ items:')[1].split('"""')[1];
  assert.match(source.split('private func remember(_ items:')[1].split('"""')[0],/clip\.gallery/);
  const remember=new Function('ids',mark);
  remember(items.flatMap(item=>[item.url,...item.gallery.map(x=>x.url)]));
  assert.equal(rendered(page).length,0);
  delete globalThis.__pricoveryExclude;
  console.log('PASS all children of one gallery stay seen across repeat scans.');
}

{
  const page=doc();
  const tile={...picture('/cover.jpg',500,750),getAttribute:q=>q==='data-video-src'?'/full/movie.mp4':null};
  page.querySelectorAll=q=>q==='img'||q==='.tile'?[tile]:[];
  globalThis.__pricoveryMedia='.tile';
  globalThis.__pricoveryMode='linked';
  const read=()=>rendered(page);
  assert.deepEqual(read().map(m=>[m.url,m.kind,m.taught]),[['https://art.example/full/movie.mp4','directVideo',true]]);
  tile.getAttribute=q=>q==='data-video-src'?'/hover/teaser.mp4':null;
  assert.equal(read().length,0);
  delete globalThis.__pricoveryMedia;
  delete globalThis.__pricoveryMode;
  console.log('PASS taught full source survives Full links mode without accepting hover paths.');
}
{
  const a=anchor('/watch/86','Film');
  const ad={...video(720,1280),localName:'video',currentSrc:'https://video.example/ad-video.mp4',
    closest:q=>q.includes('data-ad-slot')?{}:null};
  const page=doc([a],[ad]);
  const query=page.querySelectorAll;
  page.querySelectorAll=q=>q==='video,img,source,a[href]'?[a,ad]:query(q);
  page.querySelector=q=>q==='meta[property="og:video"]'?{content:ad.currentSrc}:null;
  assert.deepEqual(rendered(page,'https://video.example/feed').map(m=>m.url),[a.href]);
  console.log('PASS a known ad cannot re-enter through Open Graph fallback.');
}

// The quick picker must change what the user sees, even when a layer cannot
// be described by a persistent CSS selector. No site URLs or DOM text in Swift.
{
  const js=source.split('static let visualPicker = #"""')[1]?.split('"""#')[0];
  assert(js,'Missing visual picker with reversible cover removal');
  const op=new Function('document','window','location','origin','command','px','py','selection','innerWidth','innerHeight',js);
  const where=new URL('https://reader.test/video?id=5');
  const body={localName:'body'}, doc={body,documentElement:{},head:null};
  function el(tag,parent=body){
    const attrs=new Map();
    const style={getPropertyValue:k=>attrs.get(k)?.[0]||'',getPropertyPriority:k=>attrs.get(k)?.[1]||'',
      setProperty:(k,v,p)=>attrs.set(k,[v,p]),removeProperty:k=>attrs.delete(k)};
    return {localName:tag,style,isConnected:true,parentElement:parent,
      getBoundingClientRect:()=>({left:0,top:0,width:390,height:844}),querySelector:()=>null,
      matches:q=>q===tag,closest(q){return q==='video,img,a[href]' && tag==='video'?this:null}};
  }
  const cover=el('custom-mask'), icon=el('span',cover), frame=el('iframe'), movie=el('video');
  movie.currentSrc='https://cdn.test/now.mp4?sig=private';
  cover.style.setProperty('display','grid','important');
  const layers=[icon,cover,frame,movie];
  const visible=n=>n.isConnected && n.style.getPropertyValue('display')!=='none' && (n.parentElement===body || visible(n.parentElement));
  doc.elementsFromPoint=()=>layers.filter(visible);
  doc.elementFromPoint=()=>doc.elementsFromPoint()[0];
  doc.querySelectorAll=()=>[];
  const run=(cmd,id='',domain=where.origin)=>{
    const payload=op(doc,{},where,domain,cmd,.5,.5,id,390,844);
    assert.doesNotMatch(payload,/private|cdn\.test|sig=|video\?id/);
    return payload?JSON.parse(payload):null;
  };
  const top=run('pick');
  assert.deepEqual(top.boxes.map(b=>b.tag),['span','custom-mask']);
  assert.equal(visible(cover),true);
  assert(!run('hide',top.boxes[1].selector,'https://different.test'));
  const next=run('hide',top.boxes[1].selector);
  assert.equal(visible(cover),false);
  assert.equal(next.count,1);
  assert.equal(next.boxes[0].tag,'iframe');
  const open=run('hide',next.boxes[0].selector);
  assert.equal(open.count,2);
  assert.equal(doc.elementFromPoint(),movie);
  assert.equal(open.boxes[0].tag,'video');
  const pickMovie=new Function('document','window','location','origin','innerWidth','innerHeight','px','py','media','visualID',source.split('static let picker = #"""')[1].split('"""#')[0]);
  assert.equal(pickMovie(doc,{},where,where.origin,390,844,.5,.5,true,open.boxes[0].selector),'body>video:nth-of-type(1)');
  assert.equal(run('undo').count,1);assert.equal(doc.elementFromPoint(),frame);
  assert.equal(run('undo').count,0);assert.equal(cover.style.getPropertyValue('display'),'grid');
  assert.equal(cover.style.getPropertyPriority('display'),'important');
  assert.equal(doc.elementFromPoint(),icon);
  console.log('PASS foreground child and parent, two opaque covers, iframe, media handoff and exact undo.');
  const stale=run('pick').boxes[0].selector;
  icon.isConnected=false;
  assert.equal(run('hide',stale).count,0);
  assert(visible(cover));
  const old=run('pick').boxes[0].selector;
  where.search='?id=88';
  assert.equal(run('hide',old).count,0);
  assert(visible(cover));
  console.log('PASS detached layer and stale page cannot hide a replacement.');
  const nested=Array.from({length:44},()=>el('div'));
  nested.forEach((v,i)=>{v.parentElement=nested[i+1]||body});
  layers.unshift(...nested);
  const deep=run('pick');
  assert.equal(deep.boxes.length,44);
  assert.equal(run('hide',deep.boxes[43].selector).count,1);
  assert.equal(doc.elementFromPoint(),cover);
  assert.equal(run('restore').count,0);
  assert.equal(doc.elementFromPoint(),nested[0]);
  assert(!/fetch\(|\.click\(|\.submit\(|innerText|\.cookie|localStorage/.test(js));
  console.log('PASS deep layout without a CSS path and restore without reloading.');
  delete globalThis.__pricoveryVisual;
}
