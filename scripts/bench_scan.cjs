// Compare the actual embedded discovery script with a working tree or a Git baseline.
// Run from the repository root with node scripts/bench_scan.cjs [revision or path to ContentView.swift].
const fs = require('node:fs'), cp=require('node:child_process'), assert=require('node:assert/strict');
const path='Palladium/Views/ContentView.swift';
function get(ref){
 const code=!ref?fs.readFileSync(path,'utf8'):fs.existsSync(ref)?fs.readFileSync(ref,'utf8'):cp.execFileSync('git',['show',ref+':'+path],{encoding:'utf8'});
 const script=code.split('static let script = #"""')[1].split('"""#')[0].trim();
 return new Function('document','location','return '+script);
}
const builds=process.argv[2]?[get(process.argv[2]),get()]:[get()];
const loc={href:'https://example.test/stream'};
function fixture(n,kind) {
 const videos=[],photos=[],links=[],nodes=[];
 for(let i=0;i<n;i++){
   const j=i%6, width=i%3?720:1280, height=width===720?1280:720;
   const ad=i%17===2;
   const href='https://example.test/watch/'+i;
   let a,v,img;
   const common={getAttribute:()=>null,getClientRects:()=>[1],querySelectorAll:()=>[],
       closest:q=>q.includes('data-ad-slot') && ad?{}:q==='a[href]'?a:q==='figure,article,main,picture'?{}:null,
       querySelector:q=>q==='img'?img:null};
   if(kind==='photos'||j===1||j===3||j===5){
     const src='https://cdn.example.test/p/'+i+(i%13===5?'.webp':'.jpg');
     img={...common,localName:'img',currentSrc:src,src,alt:'Item '+i,naturalWidth:width,naturalHeight:height};
     photos.push(img); nodes.push(img);
   }
   if(kind==='mixed' && (j===0||j===2||j===4)){
     const src='https://cdn.example.test/t/'+i+'.mp4';
     v={...common,localName:'video',currentSrc:src,src,videoWidth:width,videoHeight:height,controls:j===0};
     videos.push(v);nodes.push(v);
   }
   if(kind==='mixed' && j>1){
     a={...common,localName:'a',href,textContent:'Item '+i};
     links.push(a);nodes.push(a);
   }
 }
 const groups={'video,img,source,a[href]':nodes,'img':photos,'video':videos,'a[href]':links};
 return {querySelectorAll:q=>groups[q]||[],querySelector:()=>null,title:'Feed'};
}
const percentile=(samples,p)=>samples.toSorted((a,b)=>a-b)[Math.ceil(samples.length*p)-1];
for(const n of [60,240,600]) for(const kind of ['mixed','photos']){
 const doc=fixture(n,kind);
 const run=fn=>fn(doc,loc);
 const out=builds.map(run);
 const signature=json=>JSON.parse(json).items.map(({url,kind,title,thumbnail,linkedVideo,taught,mediaEvidence})=>[url,kind,title,thumbnail,linkedVideo,taught,mediaEvidence]);
 const expected=signature(out[0]);
 assert.equal(expected.length,40);
 for(const entry of out)assert.deepEqual(signature(entry),expected);
 const data=builds.map(()=>[]);
 for(let i=0;i<60;i++){
    for(let k=0;k<builds.length;k++){
       const j=(i+k)%builds.length;
       const start=performance.now(),payload=run(builds[j]);
       const ms=performance.now()-start;
       if(i>=9)data[j].push(ms);
       assert.equal(payload,out[j]);
    }
 }
 console.log(JSON.stringify({kind,n,runs:data[0].length,ms:data.map(x=>[.5,.95].map(p=>+percentile(x,p).toFixed(3)))}));
}
