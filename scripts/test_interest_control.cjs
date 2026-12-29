const fs=require('node:fs'),assert=require('node:assert/strict');
const src=fs.readFileSync('Palladium/Views/ContentView.swift','utf8');
const p=src.split('private struct PricoveryInterestBrowser')[1];
assert.ok(p,'interest browser absent');
const script=p.split('let script = """')[1].split('"""')[0];
const run=new Function('expected','px','py','path','document','location','innerWidth','innerHeight','getComputedStyle',script);
const url='https://fixture.test/post/42';
const html={localName:'html'},body={localName:'body',parentElement:html},other={localName:'div',parentElement:body};
const make=(opts={})=>({localName:'button',parentElement:body,
  matches(q){return q==='button,[role="button"]'||(opts.disabled&&q.includes(':disabled'))},closest(q){return q==='form'?opts.form?other:null:this},
  getAttribute(k){return k==='aria-pressed'?opts.pressed??null:null},
  contains(n){return n===this},getBoundingClientRect(){return {left:20,top:40,width:80,height:50}},...opts});
const b=make(),selector='body:nth-of-type(1) > button:nth-of-type(1)';
function execute({node=b,hit=node,targets=[node],expected=url,location=url,path='',style={visibility:'visible',display:'block',opacity:1}}={}){
 const doc={documentElement:html,elementFromPoint(){return hit},querySelectorAll(){return targets}};
 return run(expected,.1,.2,path,doc,{href:location},200,400,()=>style);
}
const cases=[['visible target identified',()=>JSON.parse(execute()).selector===selector],['learned location resolved',()=>JSON.parse(execute({path:selector})).selector===selector],['redirect rejected',()=>execute({location:'https://fixture.test/other'})===''],['disabled target rejected',()=>execute({node:make({disabled:true})})===''],['form control rejected',()=>execute({node:make({form:true})})===''],['overlay occlusion rejected',()=>execute({path:selector,hit:other})===''],['ambiguous saved selector rejected',()=>execute({path:selector,targets:[b,b]})===''],['missing saved selector rejected',()=>execute({path:selector,targets:[]})===''],['invisible target rejected',()=>execute({style:{visibility:'hidden',display:'block',opacity:1}})==='']];
for(const [name,fn] of cases){assert.ok(fn(),name);console.log('PASS',name)}

assert.equal(JSON.parse(execute({node:make({pressed:'false'})})).toggled,false);
assert.equal(JSON.parse(execute({node:make({pressed:'true'})})).toggled,true);
assert.equal(JSON.parse(execute()).toggled,null);
console.log('PASS explicit website toggle state is read without activating the control');
