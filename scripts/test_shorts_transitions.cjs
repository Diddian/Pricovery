// Run the isolated-world scripts used by the teaching browser and fresh scanner.
// No site, media URL, external package or credential is needed.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const source = fs.readFileSync(process.argv[2] || 'Palladium/Views/ContentView.swift', 'utf8');
const code = name => source.split('static let ' + name + ' = #"""')[1]?.split('"""#')[0].trim();
const rect = top => ({left:0, right:360, top, bottom:top+620, width:360, height:620});
function player(src, top=0) {
  return {
    localName:'video', currentSrc:src, readyState:4, paused:false, isConnected:true,
    getBoundingClientRect:()=>rect(top), getAttribute:()=>null,
    closest:()=>null, querySelector:()=>null, querySelectorAll:()=>[]
  };
}
function page(url='https://first.test/feed') {
  const location = new URL(url), world = {};
  const doc = {
    videos:[], requests:[], cards:[], now:0,
    defaultView:{performance:{getEntriesByType:()=>doc.requests}},
    querySelector:()=>null, elementFromPoint:()=>null,
    querySelectorAll(q) {
      if (q==='video' || q==='video,img,source,a[href]') return doc.videos;
      if (q.startsWith('ytm-reel-item-renderer')) return doc.cards;
      return [];
    },
  };
  const env = {
    document:doc, origin:location.origin, location, globalThis:world,
    performance:{now:()=>doc.now},
    innerHeight:800, innerWidth:390, getComputedStyle:()=>({scrollSnapType:'y mandatory'})
  };
  function invoke(name, args={}) {
    const body = code(name);
    assert.ok(body, 'production script missing: '+name);
    const values = {...env,...args};
    const prefix = ['script','advanceScript'].includes(name) ? 'return ' : '';
    return new Function(...Object.keys(values),prefix+body)(...Object.values(values));
  }
  const read = ()=>JSON.parse(invoke('script'));
  const snapshot = ()=>JSON.parse(invoke('inventory',{trialBatch:true}));
  return {location,doc,invoke,read,snapshot};
}

{
  const {doc,location,snapshot,invoke,read} = page('https://m.youtube.com/shorts/');
  const id = i=>'clip_'+String(i).padStart(6,'0');
  const link = i=>location.origin+'/shorts/'+id(i);
  const poster = i=>'https://i.ytimg.com/vi/'+id(i)+'/hqdefault.jpg';
  function slot(top) {
    const v=player('blob:https://m.youtube.com/slot',top);
    const card={
      getAttribute:k=>k==='video-id'?v.key:null,
      querySelector:q=>q==='img,video[poster]'?v:null,closest:()=>null
    };
    v.closest=q=>q.includes('ytd-reel-video-renderer')?card:null;
    doc.videos.push(v);
    doc.cards.push(card);
    return v;
  }
  const previous=slot(-820), active=slot(0), next=slot(860);
  next.paused=true;
  for(let turn=1;turn<=50;turn++){
    previous.key=id(turn-1);
    active.key=id(turn);
    next.key=id(turn+1);
    active.poster=poster(900+turn);
    location.href=link(turn)+'?feature=share';
    const current=snapshot().rows.filter(r=>r.playing);
    assert.deepEqual(current.map(r=>r.url),[link(turn)]);
    assert.ok(current[0].method.startsWith('resource:post:resolve:'));
    invoke('inventory',{autoPosts:true});
    invoke('continuationScript',{action:'read',direction:'auto',route:'shorts/*',idKey:''});
    const rows=read().items;
    assert.equal(rows[0].url,link(turn));
    assert.equal(rows[0].thumbnail,poster(turn));
    assert.ok(rows.every(i=>i.linkedVideo && i.postLink===i.url && [link(turn-1),link(turn),link(turn+1)].includes(i.url)));
  }
  active.key=null;
  assert.deepEqual(snapshot().rows.filter(r=>r.playing).map(r=>r.url),[link(50)]);
}
console.log("PASS 50 Shorts transitions despite offscreen playback and stale poster art");
