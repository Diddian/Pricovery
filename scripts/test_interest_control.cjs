const fs=require('node:fs'),assert=require('node:assert/strict');
const src=fs.readFileSync('Palladium/Views/ContentView.swift','utf8');
const p=src.split('private struct PricoveryInterestBrowser')[1];
assert.ok(p,'interest browser absent');
const identity = name => src.split('static let '+name+' = #"""')[1].split('"""#')[0];
const shared = identity('mediaIdentity') + identity('controlIdentity');
const script = p.split('PricoveryWebsiteControl.controlIdentity + """')[1].split('"""')[0];
const run = new Function('expected','resource','px','py','path','document','location','innerWidth','innerHeight','getComputedStyle',shared+script);
const url='https://fixture.test/post/42';
const html={localName:'html'},body={localName:'body',parentElement:html},other={localName:'div',parentElement:body};
const make=(opts={})=>({localName:'button',parentElement:body,
  matches(q){return q==='button,[role="button"]'||(opts.disabled&&q.includes(':disabled'))},closest(q){if(q.startsWith('form'))return opts.form ? other : null; if(q.startsWith('article'))return opts.card ?? null; return this},
  getAttribute(k){return k==='aria-pressed'?opts.pressed??null : k==='aria-label'?opts.label??null:null},
  contains(n){return n===this},getBoundingClientRect(){return {left:20,top:40,width:80,height:50}},...opts});
const b=make(),selector='body:nth-of-type(1) > button:nth-of-type(1)';
function execute({node=b,hit=node,targets=[node],expected=url,location=url,path='',style={visibility:'visible',display:'block',opacity:1}}={}){
 const doc={documentElement:html,elementFromPoint(){return hit},querySelectorAll(){return targets}};
 return run(expected,'',.1,.2,path,doc,{href:location},200,400,()=>style);
}
const cases=[['visible target identified',()=>JSON.parse(execute()).selector===selector],['learned location resolved',()=>JSON.parse(execute({path:selector})).selector===selector],['redirect rejected',()=>execute({location:'https://fixture.test/other'})===null],['disabled target rejected',()=>execute({node:make({disabled:true})})===''],['form control rejected',()=>execute({node:make({form:true})})===''],['overlay occlusion rejected',()=>execute({path:selector,hit:other})===''],['ambiguous saved selector rejected',()=>execute({path:selector,targets:[b,b]})===''],['missing saved selector rejected',()=>execute({path:selector,targets:[]})===''],['invisible target rejected',()=>execute({style:{visibility:'hidden',display:'block',opacity:1}})==='']];
for(const [name,fn] of cases){assert.ok(fn(),name);console.log('PASS',name)}

assert.equal(JSON.parse(execute({node:make({pressed:'false'})})).toggled,false);
assert.equal(JSON.parse(execute({node:make({pressed:'true'})})).toggled,true);
assert.equal(JSON.parse(execute()).toggled,null);
console.log('PASS explicit website toggle state is read without activating the control');

const action = src.split('let script = mediaIdentity + controlIdentity + #"""')[1].split('"""#')[0];
const activate = new Function('expected','resource','path','activate','expectedKey','document','location','getComputedStyle',shared+action);
const card = {contains: n => n.card === card};
const resource = 'https://fixture.test/media/42.mp4';
const video = {currentSrc:resource,closest:() => card};
let taps=0;
const like=make({pressed:'false',label:'Like',card,click(){taps++}});
const desired='button||Like';
function send({node=like,hit=node,media=[video],location=url,expectedKey=desired,resourceURL=resource,dispatch=true}={}){
 const doc={elementFromPoint:()=>hit,querySelectorAll:q=>q==='video,img'?media:[node]};
 return activate(url,resourceURL,selector,dispatch,expectedKey,doc,{href:location},()=>({visibility:'visible',display:'block',opacity:1}));
}
assert.equal(send({dispatch:false}),desired);
assert.equal(taps,0);
assert.equal(send({resourceURL:'https://fixture.test/media/43.mp4'}),'');
assert.equal(send({media:[video,video]}),'');
assert.equal(send({expectedKey:'button||Unrelated'}),'');
assert.equal(send({hit:other}),'');
assert.equal(send({location:'https://fixture.test/post/43'}),null);
assert.equal(send({node:make({label:'Like',pressed:'false',click(){taps++}})}),'');
assert.equal(send({node:make({card,label:'Like',pressed:'true',click(){taps++}})}),'sent');
assert.equal(send({node:make({card,label:'Like',click(){taps++}})}),'');
assert.equal(taps,0);
assert.equal(send(),'sent');
assert.equal(taps,1);
console.log('PASS taught Like dispatches once only for a matching, unselected control on the exact tape');
