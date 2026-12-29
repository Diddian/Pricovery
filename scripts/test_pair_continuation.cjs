// Actual production scroll scripts, deterministic delayed-WK-like DOM, and card parser.
const fs=require('node:fs'),assert=require('node:assert/strict');
const src=fs.readFileSync(process.argv[2]||'Palladium/Views/ContentView.swift','utf8');
const code=name=>src.split('static let '+name+' = #"""')[1]?.split('"""#')[0];
const invoke=(body,args)=>new Function(...Object.keys(args),body)(...Object.values(args));
function delayedFixture(){
 let callbacks=[];
 const root={clientHeight:500,scrollHeight:2200,scrollTop:0,scrollLeft:0,clientWidth:390,scrollWidth:390,closest:()=>null,
  getBoundingClientRect:()=>({width:390,height:500,top:0,bottom:500}),querySelector:()=>({}),matches:()=>true,
  addEventListener:(name,fn)=>callbacks.push(fn),scrollBy({top}){setTimeout(()=>{this.scrollTop+=top;callbacks.splice(0).forEach(f=>f());},50)}};
 const video={parentElement:root,closest:()=>null};const doc={scrollingElement:root,documentElement:root,elementFromPoint:()=>video,querySelectorAll:()=>[video],addEventListener:(n,fn)=>callbacks.push(fn)};
 return {root,doc,env:{document:doc,innerWidth:390,innerHeight:800,getComputedStyle:()=>({overflowY:'auto',scrollSnapType:'none'})}};
}
(async()=>{
 let old=delayedFixture(); const oldResult=invoke('return '+code('advanceScript').trim(),old.env);assert.equal(oldResult,false);await new Promise(r=>setTimeout(r,80));assert.ok(old.root.scrollTop>0);console.log('PASS baseline immediate offset predicate returns false despite delayed actual movement');
 assert.ok(code('taughtScrollScript'),'Missing request/settle taught path');let next=delayedFixture();const requested=invoke(code('taughtScrollScript'),{...next.env,direction:'down'});assert.equal(requested,true);assert.equal(next.root.scrollTop,0);await new Promise(r=>setTimeout(r,80));assert.ok(globalThis.__pricoveryMotion.done&&next.root.scrollTop>0);console.log('PASS taught request then delayed offset/event confirmation');
 next.root.scrollTop=next.root.scrollHeight-next.root.clientHeight;assert.equal(invoke(code('taughtScrollScript'),{...next.env,direction:'down'}),false);console.log('PASS no new scroll request at static bottom');delete globalThis.__pricoveryMotion;
 const base='https://fixture.test/feed';const mk=(href,photo=false)=>{const a={href,localName:'a',textContent:'',getAttribute:k=>k==='href'?href:null,closest:()=>null,hasAttribute:()=>false,querySelector:q=>q==='img'?img:null};const img={naturalWidth:360,naturalHeight:640,src:photo?'https://fixture.test/real.jpg':'https://fixture.test/shared.jpg',localName:'img',getAttribute:()=>null,closest:q=>q==='a[href]'?a:null};return [a,img]};
 const rows=[mk('https://fixture.test/watch?v=one'),mk('https://fixture.test/watch?v=two'),mk('https://fixture.test/real.jpg',true)], anchors=rows.map(r=>r[0]),images=rows.map(r=>r[1]);
 const document={querySelector:()=>null,querySelectorAll:q=>q==='a[href]'?anchors:q==='img'?images:[]};
 globalThis.__pricoveryPair={route:'watch',idKey:'v'};
 const result=JSON.parse(invoke('return '+code('script').trim(),{document,location:{href:base}}));delete globalThis.__pricoveryPair;
 const pair=result.items.filter(r=>r.linkedVideo===true);assert.equal(pair.length,2);assert.equal(new Set(pair.map(x=>x.postLink)).size,2);assert.ok(result.items.some(x=>x.kind==='image'&&x.url.endsWith('/real.jpg')));console.log('PASS explicit structural pair: same thumbnail, distinct posts, genuine photo retained');
})().catch(err=>{console.error(err);process.exit(1)});
