// Production WebKit scripts exercised against an offline changing feed. No accounts or network.
const fs=require('node:fs'),assert=require('node:assert/strict');
const src=fs.readFileSync(process.argv[2]||'Palladium/Views/ContentView.swift','utf8');
const read=k=>src.split('static let '+k+' = #"""')[1]?.split('"""#')[0]?.trim();
const loc=new URL('https://feed.test/'), origin=loc.origin;
const body={localName:'body'}, all=[], selectors={}, fields={};
const uri=s=>new URL(s,origin).href;
let count=0;
function check(name,ok){assert.ok(ok,name);console.log('PASS',name);count++}
function make(localName,parentElement,opts={}){
  const n={localName,parentElement,isConnected:true,
    getBoundingClientRect:()=>({left:0,top:0,width:300,height:500,bottom:500,right:300}),
    matches(q){return (q==='a[href]'&&!!this.href)||q.split(',').includes(localName)||(selectors[q]||[]).includes(n)},
    closest(q){return this.matches(q)?this:parentElement?.closest?.(q)||null},
    contains(e){for(;e;e=e.parentElement)if(e===this)return true;return false},
    getAttribute:()=>null,querySelector(q){return this.querySelectorAll(q)[0]||null},
    querySelectorAll(q){return all.filter(e=>e!==this&&this.contains(e)&&e.matches(q))},
    ...opts};
  all.push(n);return n;
}
const post='body>main:nth-of-type(1)>article',main=make('main',body);
function tag(n,r,selector){(selectors[selector]??=[]).push(n);fields[selector]=r;return n}
function card(i){
  const root=tag(make('article',main),'post',post);
  const elem=(tagName,r,o,k=1)=>tag(make(tagName,root,o),r,post+'>'+tagName+':nth-of-type('+k+')');
  const author=elem('span','creator',{textContent:'@astro_'+i});
  const caption=elem('p','caption',{textContent:'Caption '+i});
  const avatar=elem('img','avatar',{src:uri('avatar'+i+'.jpg'),naturalWidth:512,naturalHeight:512});
  const cover=elem('img','thumbnail',{src:uri('poster'+i+'.jpg'),naturalWidth:500,naturalHeight:700},2);
  const controls=elem('div','controls',{});
  make('img',controls,{src:uri('button'+i+'.png'),naturalWidth:480,naturalHeight:480});
  const ad=elem('aside','ad',{});
  make('video',ad,{currentSrc:uri('paid'+i+'.mp4')});
  const teaser=elem('video','preview',{currentSrc:uri('tiny'+i+'.mp4'),controls:true});
  const v=elem('video','video',{currentSrc:uri('full'+i+'.mp4'),controls:true,videoWidth:540,videoHeight:920,paused:false,readyState:4},2);
  const perma=elem('a','permalink',{href:uri('detail?id='+i)});
  return {v,teaser,author,caption,avatar,cover,perma};
}
const a=card(1),b=card(2),rail=tag(make('section',body,{scrollLeft:0,scrollWidth:880,clientWidth:320,
  scrollBy({left}){this.scrollLeft+=left}}),'related','body>section:nth-of-type(1)');
for(const href of ['/item/alpha','/item/beta','/logout','https://outside.test/foreign'])make('a',rail,{href:uri(href)});
const photo=make('img',main,{src:uri('scenery.jpg'),naturalWidth:720,naturalHeight:480});
const requests=[{name:uri('paid1.mp4')},{name:uri('r1.mp4')},{name:uri('r2.mp4')}];
const overlay=make('div',body),doc={body,querySelectorAll:q=>selectors[q]||all.filter(e=>e.matches(q)),
 querySelector(q){return this.querySelectorAll(q)[0]||null},elementFromPoint:()=>overlay,
 elementsFromPoint:()=>[overlay,a.v],defaultView:{performance:{getEntriesByType:()=>requests}}};
const call=(name,args={})=>{
 const values={document:doc,location:loc,origin,innerWidth:400,innerHeight:800,window:{},...args};
 const code=read(name);assert(code,name);
 return new Function(...Object.keys(values),(['script','advanceScript'].includes(name)?'return ':'')+code)(...Object.values(values));
};
const rows=()=>JSON.parse(call('script')).items;
const has=(items,key)=>items.some(x=>x.url.endsWith(key));
a.v.currentSrc=uri('reused.mp4'); b.v.currentSrc=uri('reused.mp4');
call('loadLayout',{fields});
const reused=rows().filter(x=>x.url.endsWith('reused.mp4'));
check('duplicate URL across distinct post owners cannot mix creator caption post or thumbnail',
  reused.length===1 && reused[0].evidencePath==='Ambiguous media owner' &&
  !reused[0].creator && !reused[0].caption && !reused[0].postLink && !reused[0].thumbnail);
