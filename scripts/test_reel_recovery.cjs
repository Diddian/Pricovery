// Run from the checkout being tested. Only synthetic DOM, zero site requests.
const fs=require('node:fs'), assert=require('node:assert/strict');
const swift=fs.readFileSync('Palladium/Views/ContentView.swift','utf8');
const read=name=>swift.split('static let '+name+' = #"""')[1].split('"""#')[0].trim();
const scan=new Function('document','location','return '+read('script'));
const loc=new URL('https://www.sample.test/video?Id=');
const body={localName:'body'};
const node=(tag,extra={})=>({localName:tag,parentElement:body,isConnected:true,
  getBoundingClientRect:()=>({left:0,top:0,bottom:810,right:390,width:390,height:810}),
  matches:q=>q.startsWith('body>')||q.split(',').includes(tag),
  closest:()=>null,getAttribute:()=>null,querySelector:()=>null,querySelectorAll:()=>[],...extra});
const link=path=>node('a',{href:new URL(path,loc).href});
const pic=(a,props={})=>node('img',{src:'https://img.test/opaque.jpg',naturalWidth:360,naturalHeight:480,
  closest:s=>s==='a[href]'?a:null,...props});
const doc=(q={},more={})=>({body,querySelectorAll:k=>q[k]||[],querySelector:()=>null,elementFromPoint:()=>null,...more});
const items=(d,where=loc)=>JSON.parse(scan(d,where)).items;
const urls=(...args)=>items(...args).map(x=>x.url);
let failed=0,total=0;
function test(name,fn){
  total++;
  try{fn();console.log('PASS',name)}catch(e){failed++;console.log('FAIL',name,e.message.slice(0,170))}
  finally { for(const key of Object.keys(globalThis))if(key.startsWith('__pricovery'))delete globalThis[key]; }
}
test('empty ID lists real query posts only, in encounter order',()=>{
  const aa=['?ID=42','?id=44','?id=','?page=2','?id=42&action=delete','?id=2&redirect_uri=foo','?ID=42'].map(link);
  assert.deepEqual(urls(doc({'a[href]':aa})),aa.slice(0,2).map(a=>a.href))
});
test('query player changes its ID and exposes next posts',()=>{
  const frames=['a','b','c'].map(k=>new URL('?id='+k,loc));
  const all=frames.flatMap(where=>urls(doc(),where));
  assert.deepEqual(all,frames.map(String));
});
test('directory with no posts stays empty',()=>assert.deepEqual(urls(doc()),[]));
test('thumbnail ID points to a video, not the poster',()=>{
  const a=link('/video?id=777'), img=pic(a);
  const hits=items(doc({'a[href]':[a],img:[img]}));
  assert.deepEqual(hits.map(x=>x.url),[a.href]);assert(hits[0].linkedVideo);
});
test('opaque grid with ordinary images opens detail pages',()=>{
  const aa=['/detail/111','/detail/112'].map(link),imgs=aa.map(a=>pic(a));
  assert.deepEqual(urls(doc({img:imgs,'a[href]':aa})),aa.map(a=>a.href))
});
test('sibling duration link and lazy poster on a tile',()=>{
  const a=link('/post/551');
  const box=node('article',{querySelectorAll:q=>q==='a[href]'?[a]:[],querySelector:q=>q.includes('duration')?{}:null});
  assert.deepEqual(urls(doc({img:[pic(null,{parentElement:box})]})),[a.href]);
});
test('lazy data-href and marker on parent',()=>{
  const box=node('div',{getAttribute:q=>q==='data-href'?'/video?id=A':null});
  assert.deepEqual(urls(doc({img:[pic(null,{parentElement:box})]})),[new URL('?id=A',loc).href]);
});
test('explicit photo and ordinary photo post stay photos',()=>{
  const a=link('/photo/original.webp'), img=pic(a), other=pic(link('/photo/4'));
  assert.deepEqual(urls(doc({img:[img,other]})),[a.href,other.src])
});
test('a detail player wrapped by another link retains its real stream',()=>{
  globalThis.__pricoveryDetail=true;
  const v=node('video',{currentSrc:'https://cdn.test/full.mp4',controls:true,closest:q=>q==='a[href]'?link('/watch/other'):null});
  assert.deepEqual(urls(doc({video:[v]})),[v.currentSrc]);
});
test('mobile shorts finds a www canonical URL without changing host',()=>{
  const where=new URL('https://m.Youtube.Com/shorts');
  const d=doc({},{querySelector:q=>q.includes('canonical')?link('https://www.youtube.com/shorts/abcdEFG1234?token=drop'):null});
  assert.deepEqual(urls(d,where),['https://m.youtube.com/shorts/abcdEFG1234']);
});
test('mobile feed card href and spoofed sibling host',()=>{
  const where=new URL('https://m.youtube.com/shorts');
  const aa=['https://www.youtube.com/shorts/123456789ab','https://youtube.com.attacker.test/shorts/22222222222','https://m.youtube.com/shorts','https://m.youtube.com/shorts/123456789ac'].map(link);
  assert.deepEqual(urls(doc({'a[href]':aa}),where),['https://m.youtube.com/shorts/123456789ab','https://m.youtube.com/shorts/123456789ac']);
});
const inventory=(d,args={})=>new Function('document','location','origin','innerWidth','innerHeight','actionIndex','action','matchRule',read('inventory'))(d,loc,loc.origin,390,844,args.id,args.action,args.rule);
const invoke=(d,id,action)=>inventory(d,{id,action});
test('inspector opens the actual thumbnail destination, rejects recycled rows',()=>{
  const a=link('/video?id=876'), img=pic(a), d=doc({img:[img]});
  const rows=JSON.parse(inventory(d)); assert.equal(rows[0].openHost,loc.hostname);
  assert.equal(invoke(d,0,'open'),a.href); a.href=link('/video?id=879').href;
  assert.equal(invoke(d,0,'open'),'');
});
test('inspector ignores script, credentials and destructive links',()=>{
  for(const path of ['javascript:alert(1)','https://user:pw@example.test/a','/delete/7','/video?id=3&action=logout']){
    const d=doc({img:[pic(link(path))]});assert(!JSON.parse(inventory(d))[0].openHost);assert.equal(invoke(d,0,'open'),'')
  }
});
function lesson(d,expected,channel) {
  const rows=JSON.parse(inventory(d));
  assert(!JSON.stringify(rows).includes('secret'));const row=rows.find(x=>x.canUse);assert(row);
  const pick=JSON.parse(invoke(d,row.id,'use')); assert.equal(pick.url,expected);
  assert(pick.method.startsWith('resource:'+channel+':'));assert.doesNotMatch(pick.method,/secret|cdn\.test|https|[?\/]/);
  return pick.method;
}
test('currentSrc teaches future rotated videos on the same CDN',()=>{
  const v=node('video',{currentSrc:'https://cdn.test/1.mp4?token=secret'});
  const d=doc({video:[v]}), rule=lesson(d,v.currentSrc,'player');
  v.currentSrc='https://cdn.test/2.mp4?token=new';assert.equal(invoke(d,0,'use'),'');
  globalThis.__pricoveryMedia=rule;inventory(d,{rule});
  const hits=items(d);assert.equal(hits[0]?.url,v.currentSrc);assert(hits[0]?.taught);
});
test('request-only MP4 teaching follows same format and host, excludes marked ads',()=>{
  let entries=[{name:'https://cdn.test/1.mp4?sig=secret'}];
  const d=doc({},{defaultView:{performance:{getEntriesByType:()=>entries}}});
  const rule=lesson(d,entries[0].name,'request');
  entries=['https://cdn.test/2.mp4','https://cdn.test/ads/3.mp4','https://cdn.test/4.m3u8','https://other.test/5.mp4'].map(name=>({name}));
  globalThis.__pricoveryMedia=rule;inventory(d,{rule});
  assert.deepEqual(urls(d),[entries[0].name]);assert(items(d)[0]?.taught);
});
test('video attributes, direct links and manifests are usable without a visible player',()=>{
  const url='https://cdn.test/playlist.m3u8?sig=secret';
  lesson(doc({img:[pic(null,{getAttribute:k=>k==='data-video-src'?url:null})]}),url,'attribute');
  lesson(doc({'a[href]':[link(url)]}),url,'link');
});
test('protected and object URLs are never direct candidates',()=>{
  const v=node('video',{mediaKeys:{},currentSrc:'https://cdn.test/1.mp4'});
  const d=doc({video:[v,node('video',{currentSrc:'blob:https://www.sample.test/item'})]},
    {defaultView:{performance:{getEntriesByType:()=>[{name:v.currentSrc}]}}});
  assert(!JSON.parse(inventory(d)).some(r=>r.canUse));
});
const pick=(d,media)=>new Function('document','window','location','px','py','media','origin','innerWidth','innerHeight',read('picker'))(d,{},loc,.5,.5,media,loc.origin,390,844);
test('picker reaches media behind a non-media intercepting layer',()=>{
  const top=node('div'),v=node('video',{closest:q=>q==='video,img,a[href]'?v:null});
  const d=doc({video:[v]},{elementsFromPoint:()=>[top],elementFromPoint:()=>top});
  assert.equal(pick(d,true),'body>video:nth-of-type(1)');
});
test('allow user-selected full-height non-form layer to be outlined and hidden',()=>{
  const top=node('div'),d=doc({},{elementsFromPoint:()=>[top],elementFromPoint:()=>top,querySelector:()=>top});
  const path=pick(d,false);
  const boxes=new Function('document','window','location','origin','selector','media','innerWidth','innerHeight','getComputedStyle',read('targetBox'))(d,{},loc,loc.origin,path,false,390,844,()=>({position:'static'}));
  assert.equal(JSON.parse(boxes)[0]?.selector,path);
  top.setAttribute=()=>{};top.style={setProperty:(name,x)=>top[name]=x};
  new Function('document','location','origin','hidden','media','MutationObserver','innerHeight','innerWidth','getComputedStyle',read('applyRules'))(d,loc,loc.origin,[path],'',class{observe(){}},844,390,()=>({position:'static'}));
  assert.equal(top.display,'none')
});

test('repeating opaque tiles find distinct media permalinks',()=>{
  const aa=['/abc/837393','/abc/916792'].map(link);
  assert.deepEqual(urls(doc({'a[href]':aa,img:aa.map(a=>pic(a))}),new URL('https://www.sample.test/grid')),aa.map(a=>a.href))
});
test('query route and current player occupy one slot, plus the next link',()=>{
  const where=new URL('?id=1',loc), a=link('?id=2');
  const v=node('video',{currentSrc:'https://cdn.test/now.mp4',controls:true});
  const rows=items(doc({video:[v],'a[href]':[a]}),where);
  assert.equal(rows.length,2);
  assert(rows.some(x=>x.url===v.currentSrc&&x.postLink===where.href));
  assert(rows.some(x=>x.url===a.href));
});
test('direct link from an image is actionable in the image row',()=>{
  const a=link('https://cdn.test/1.mp4?token=secret'), d=doc({img:[pic(a)],'a[href]':[a]});
  const rows=JSON.parse(inventory(d)); assert(rows[0]?.canUse);assert.equal(JSON.parse(invoke(d,0,'use')).url,a.href);
});
test('same document changes do not authorize actions from a stale report',()=>{
  const a=link('/video?id=876'), d=doc({img:[pic(a)]});
  inventory(d);
  const old=loc.href;
  try { loc.search='?Id=12';assert.equal(invoke(d,0,'open'),''); }
  finally { loc.href=old; }
});
test('an ad and the associated MP4 request cannot teach the feed',()=>{
  const src='https://cdn.test/99.mp4';
  const ad=node('video',{currentSrc:src,closest:q=>q.includes('data-ad-unit')?{}:null});
  const d=doc({video:[ad]},{defaultView:{performance:{getEntriesByType:()=>[{name:src}]}}});
  assert(!JSON.parse(inventory(d)).some(r=>r.canUse));
});
test('same-origin mobile links resolve even after history changes',()=>{
  const frames=['a','b','c'].map(k=>new URL('https://m.youtube.com/shorts/'+k.repeat(11)));
  globalThis.__pricoveryExclude=new Set();
  for(const frame of frames){
    assert.deepEqual(urls(doc(),frame),[frame.href]);
    globalThis.__pricoveryExclude.add(frame.href);
    assert.deepEqual(urls(doc(),frame),[]);
  }
});
test('learned resource continuation advances beyond 40 known entries',()=>{
  const entries=Array.from({length:50},(_,i)=>({name:'https://cdn.test/'+i+'.mp4'}));
  const d=doc({},{defaultView:{performance:{getEntriesByType:()=>entries}}});
  const rule=lesson(d,entries.at(-1).name,'request');
  globalThis.__pricoveryMedia=rule;inventory(d,{rule});
  const first=urls(d);assert.equal(first.length,40);
  globalThis.__pricoveryExclude=new Set(first);inventory(d,{rule});
  assert.equal(urls(d).length,10)
});
test('unmarked preview URL cannot become a lesson by group selection',()=>{
  const entries=['https://cdn.test/hover/2.mp4','https://cdn.test/real.mp4'].map(name=>({name}));
  const d=doc({},{defaultView:{performance:{getEntriesByType:()=>entries}}});
  const rule=lesson(d,entries[1].name,'request');
  globalThis.__pricoveryMedia=rule;inventory(d,{rule});
  assert.deepEqual(urls(d),[entries[1].name])
});
test('a late learner cannot reuse stream candidates on another route',()=>{
  const v=node('video',{currentSrc:'https://cdn.test/1.mp4'}), d=doc({video:[v]});
  const rule=lesson(d,v.currentSrc,'player');
  globalThis.__pricoveryMedia=rule;inventory(d,{rule});
  assert.deepEqual(urls(doc(),new URL('https://other.example/')),[]);
});
test('linked thumbnail respects inline override',()=>{
  globalThis.__pricoveryMode='inline';
  const a=link('/post/223'),img=pic(a);
  assert.deepEqual(urls(doc({img:[img]})),[img.src]);
});
test('mobile feed takes only explicit video IDs from Shorts renderers',()=>{
  const aa=['abcdEFG1234','xyz_ABC-123','nope','abcDEF12345'].map((id,i)=>node('ytm-reel-item-renderer',{
    getAttribute:q=>q==='data-video-id'?id:null,closest:q=>i===3&&q.includes('data-ad-slot')?{}:null}));
  const d=doc({},{querySelectorAll:q=>q.includes('ytm-reel-item-renderer')?aa:[]});
  assert.deepEqual(urls(d,new URL('https://m.youtube.com/shorts')),['https://m.youtube.com/shorts/abcdEFG1234','https://m.youtube.com/shorts/xyz_ABC-123']);
  assert.deepEqual(urls(d,new URL('https://m.youtube.com.example.org/shorts')),[]);
});
test('a short with a tracking query and its canonical share a slot',()=>{
  const where=new URL('https://m.youtube.com/shorts/abcdEFG1234?si=copy');
  const d=doc({},{querySelector:q=>q.includes('canonical')?link('https://www.youtube.com/shorts/abcdEFG1234'):null});
  assert.deepEqual(urls(d,where),['https://m.youtube.com/shorts/abcdEFG1234']);
});
test('single-page active video is not exchanged for a sibling next-post link',()=>{
  globalThis.__pricoveryDetail=true;
  const box=node('div',{querySelectorAll:q=>q==='a[href]'?[link('?id=93')]:[]});
  const movie=node('video',{currentSrc:'https://cdn.test/current.mp4',parentElement:box,autoplay:true});
  assert.deepEqual(urls(doc({video:[movie]})),[movie.currentSrc]);
});
test('changed links are revalidated even if the image is identical',()=>{
  const a=link('/video?id=1'),img=pic(a),d=doc({img:[img]});
  inventory(d);
  a.href=link('/video?id=2').href;
  assert.equal(invoke(d,0,'open'),'');inventory(d);assert.equal(invoke(d,0,'open'),a.href)
});
test('an image nested in a real photo gallery is not a video grid',()=>{
  const aa=['/album/775','/album/779'].map(link),imgs=aa.map((a,i)=>pic(a,{src:'https://cdn.test/'+i+'.webp'}));
  assert.deepEqual(urls(doc({img:imgs})),imgs.map(x=>x.src));
});
console.log(total-failed+'/'+total+' passed');if(failed)process.exitCode=1;
