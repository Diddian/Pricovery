const fs=require('node:fs');const assert=require('node:assert/strict');
const src=fs.readFileSync(process.argv[2]||'Palladium/Views/ContentView.swift','utf8');
const code=src.split('static let loadLayout = #"""')[1].split('"""#')[0];
let pass=0,fail=0;function check(label,ok){console.log((ok?'PASS ':'FAIL ')+label);ok?pass++:fail++}
function fixture({players=1,active=null,visible=[1,2,3],ids=false,playerID=null,inside=false}={}){
 const all=[],selectors={},fields={};
 const R=(top=90)=>({width:200,height:45,top,bottom:top+45,left:0,right:200});
 function n(localName,parentElement,attrs={},props={}){const x={localName,parentElement,isConnected:true,attrs,
  getAttribute(k){return this.attrs[k]??null},
  matches(q){return q.split(',').some(t=>t===localName||t.match(/^\[([a-z-]+)\]$/)?.[1] in this.attrs)},
  closest(q){return this.matches(q)?this:parentElement?.closest(q)||null},
  contains(y){for(;y;y=y.parentElement)if(y===this)return true;return false},
  querySelectorAll(q){return all.filter(y=>y!==this&&this.contains(y)&&y.matches(q))},
  getBoundingClientRect:()=>R(),...props};all.push(x);return x}
 const body=n('body',null),main=n('main',body),outer=n('div',main),rail=n('div',outer);
 const roots=[],labels=[];
 for(let i=1;i<=3;i++){const root=n('div',rail,{...(active===i?{'aria-current':'true'}:{}),...(ids?{'data-post-id':String(i)}:{})},{getBoundingClientRect:()=>R(visible.includes(i)?90:900)});const label=n('p',root,{}, {textContent:'Title '+i,getBoundingClientRect:()=>R(visible.includes(i)?90:900)});roots.push(root);labels.push(label);
 const path='body>main:nth-of-type(1)>div:nth-of-type(1)>div:nth-of-type(2)>div:nth-of-type('+i+')>p:nth-of-type(1)';selectors[path]=[label];fields[path]='title'; if(inside)n('video',root,{},{currentSrc:'https://feed.test/'+i+'.mp4'});}
 const media=[];for(let i=0;i<players;i++)media.push(n('video',main,playerID?{'data-post-id':String(playerID)}:{},{currentSrc:'https://feed.test/current'+i+'.mp4',getBoundingClientRect:()=>({width:300,height:500,top:100,bottom:600,left:0,right:300})}));
 const document={body,querySelectorAll:q=>selectors[q]||all.filter(x=>x.matches(q))};const location=new URL('https://feed.test/');
 new Function('document','location','origin','fields','innerWidth','innerHeight',code)(document,location,location.origin,fields,400,800);
 const layout=()=>globalThis.__pricoveryFields();return {layout,roots,labels,media,all:title=>all.filter(x=>x.localName===title),value:()=>layout().field(media[0],'title')?.textContent??null};
}
for(let i=1;i<=3;i++){const f=fixture({visible:[i]});check('single visible recycled slot '+i,f.value()==='Title '+i);check('audit current title '+i,f.layout().textAudit(f.media[0]).filter(r=>r.current).map(r=>r.text).join('')==='Title '+i);}
let f=fixture({active:2});check('explicit current slide beats other visible slots',f.value()==='Title 2');
f.roots[1].attrs={};f.roots[2].attrs={'aria-current':'true'};f.labels[2].textContent='New recycled title';check('recycled slot re-evaluates fresh text',f.value()==='New recycled title');
f=fixture();check('equal candidates remain unbound',f.value()===null);
f=fixture({active:2,players:2});check('multiple detached players not guessed',f.value()===null);
f=fixture({active:2,ids:true,playerID:3});check('matching post ID takes precedence',f.value()==='Title 3');
f=fixture({active:2,ids:true,playerID:9});check('conflicting IDs remain unbound',f.value()===null);
f=fixture({active:2,players:0});check('independent text shown but not attributed to a media',f.layout().textAudit(null).some(r=>r.text==='Title 2'&&r.status==='Active slide · media not linked'&&!r.current));
f=fixture({players:0,inside:true});check('separate card label stays on own player',f.layout().field(f.all('video')[1],'title')?.textContent==='Title 2');
console.log(pass+' pass, '+fail+' fail');process.exitCode=fail?1:0;
