// Exercise card provenance using the production scanner on synthetic cards.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const source = fs.readFileSync(process.argv[2] || 'Palladium/Views/ContentView.swift', 'utf8');
const scanner = source.split('static let script = #"""')[1].split('"""#')[0].trim();
const host = 'https://fixture.test';
const covers = [], anchors = [];
function add(n, role) {
  const post = host + '/entry/' + n;
  const stream = 'https://media.test/variant/' + n + '/full.mp4?token=synthetic';
  const marker = {
    video: {'data-video-url': stream},
    photo: {},
    ad: {'data-sponsored': 'true'}
  }[role];
  const root = {localName:'article', parentElement:null, getAttribute:k=>marker[k] ?? null,
    querySelectorAll:()=>[], querySelector:()=>null};
  const href = role === 'photo' ? host + '/originals/' + n + '.jpg' : post;
  const anchor = {href, localName:'a', parentElement:root, getAttribute:k=>k==='href'?href:null,
    hasAttribute:()=>false, closest:()=>null, querySelector:q=>q==='img'?img:null};
  // Each image has its own URL, with no useful naming convention or common token.
  const img = {src:host+'/assets/'+(n*281)+'.jpg',localName:'img',parentElement:anchor,
    naturalWidth:360,naturalHeight:640,getAttribute:()=>null,
    closest:q=>q==='a[href]'?anchor:q.includes('article')?root:null};
  covers.push(img); anchors.push(anchor);
}
for (let n=1;n<=12;n++) add(n,'video');
add(13,'photo');
add(14,'ad');
const document = {querySelector:()=>null,querySelectorAll:q=>q==='img'?covers:q==='a[href]'?anchors:[]};
const result = JSON.parse(new Function('document','location','return '+scanner)(document,{href:host+'/feed'}));
const videos = result.items.filter(item=>item.cardEvidence?.role==='thumbnail');
assert.equal(new Set(videos.map(item=>item.cardEvidence.stream)).size,12,'each cover has its own observed full video');
assert.equal(new Set(videos.map(item=>item.cardEvidence.shape)).size,1,'same structural shape despite varied URLs');
assert.ok(result.items.some(item=>item.isImage !== false && item.kind==='image' && item.cardEvidence?.role==='photo'));
assert.ok(result.items.some(item=>item.cardEvidence?.role==='ad'));
console.log('PASS 12 distinct card-to-video observations, standalone photo, sponsored card');
if (process.env.PRICOVERY_CARD_BENCH === '1') {
  const {performance} = require('node:perf_hooks');
  const parse = new Function('document','location','return '+scanner);
  const location = {href:host+'/feed'};
  const timings = [];
  const before = process.cpuUsage();
  let output;
  for (let run=0;run<100;run++) {
    const start = performance.now();
    output = parse(document,location);
    timings.push(performance.now()-start);
  }
  timings.sort((a,b)=>a-b);
  console.log(JSON.stringify({scans:100,p50Ms:timings[49],p95Ms:timings[94],
    resultBytes:Buffer.byteLength(output),cpu:process.cpuUsage(before),rssBytes:process.memoryUsage().rss}));
}
