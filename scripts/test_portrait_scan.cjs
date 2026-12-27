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
