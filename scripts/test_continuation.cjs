// Discover items after a fresh load, with no network and no stored sample URLs.
const fs=require('node:fs'),assert=require('node:assert/strict');
const source=fs.readFileSync(process.argv[2]||'Palladium/Views/ContentView.swift','utf8');
const code=name=>source.split('static let '+name+' = #"""')[1]?.split('"""#')[0];
let count=0;
function check(name,ok){assert.ok(ok,name); console.log("PASS",name);count++}
function invoke(body,args){
  return new Function(...Object.keys(args),body)(...Object.values(args));
}
function fresh(address='https://fixture.test/feed'){
  const location=new URL(address);
  const el={clientHeight:800,scrollHeight:800,scrollTop:0,clientWidth:390,scrollWidth:390,scrollLeft:0};
  const media={currentSrc:location.origin+'/v1.mp4',getAttribute:()=>null,localName:'video',
        getBoundingClientRect:()=>({width:360,height:600,top:0,bottom:600,left:0,right:360}),
        closest:()=>null,parentElement:el};
  const player={querySelector:s=>s.includes('video')?media:null};
  let index=1;
  const btn={localName:'button',isConnected:true,disabled:false,form:null,innerText:'Next video',
    getAttribute:k=>k==='aria-label'?'Next video':null,
    closest:q=>q.includes('[data-player]')?player:null,contains:()=>false,getBoundingClientRect:media.getBoundingClientRect,
    click(){media.currentSrc=location.origin+'/v'+(++index)+'.mp4'}};
  const d={scrollingElement:el,documentElement:el,baseURI:location.href,elementFromPoint:()=>btn,
     links:[],scripts:[],controls:[btn],gate:false,
     querySelector:q=>d.gate&&q.includes('dialog')?{}:null,
     querySelectorAll:q=>q.includes('button')?d.controls:q.includes('script')?d.scripts:q.includes('a[href]')?d.links:q.includes('video')?[media]:[]};
  const env={location,origin:location.origin,document:d,innerWidth:390,innerHeight:800,
    getComputedStyle:()=>({overflowX:'auto',direction:'ltr',display:'block',visibility:'visible',opacity:'1'})};
  function call(action='read',direction='auto',route='',idKey='',restoreX=0,restoreY=0){
    if(!code("continuationScript"))return {moved:invoke('return '+code('advanceScript').trim(),env),links:[]};
    return JSON.parse(invoke(code("continuationScript"),{...env,action,direction,route,idKey,restoreX,restoreY}));
  }
  return {d,media,btn,el,location,call};
}
let start=fresh();
let demo=new Set();
for(let i=0;i<6;i++){demo.add(start.media.currentSrc);start.btn.click()}
const s=fresh();
const fetched=[];
for(let i=0;i<9;i++){
  if(s.call("move","next").moved&&!demo.has(s.media.currentSrc))fetched.push(s.media.currentSrc.split('/').pop());
}
check('a fresh player reaches items 7 to 10 after six taught examples',fetched.join(',')==='v7.mp4,v8.mp4,v9.mp4,v10.mp4');
s.d.gate=true;check('stop at a real gate',!s.call("move","next").moved);s.d.gate=false;
s.d.controls.push({...s.btn});check('ambiguous buttons stay untouched',!s.call("move","next").moved);s.d.controls.pop();
s.btn.innerText='Purchase';check('changed button label',!s.call("move","next").moved);
function anchor(href,ad=false){return {href,localName:'a',getAttribute:k=>k==="href"?href:null,
  closest:()=>ad?{}:null,hasAttribute:()=>false,querySelector:()=>({})}}
const grid=fresh();
grid.d.links=['/watch?Id=1','/watch?Id=2','/watch?Id=3&utm_source=t','/watch?Id=4&delete=true','https://else.test/watch?Id=5','/profile?Id=7'].map(h=>anchor(h));
grid.d.links.push(anchor('/watch?Id=6',true));
check('follow only matching, safe, real sibling links',grid.call("read","auto","watch","id").links.join('|')===[1,2,3].map(n=>'https://fixture.test/watch?Id='+n).join('|'));
const side=fresh();side.el.scrollWidth=2000;side.el.scrollBy=({left})=>{side.el.scrollLeft+=left};
check('horizontal swipe and offset',side.call('move','right').moved&&side.call('measure').x>0);
side.el.closest=q=>q.includes('carousel')?{}:null;
check('leave photo galleries alone',!side.call('move','right').moved);
const yt=fresh('https://m.youtube.com/shorts');
yt.d.links=[anchor('https://www.youtube.com/shorts/0abcdefghi1?feature=share'),anchor('https://youtube.com.else.test/shorts/CROSSSITE00')];
yt.d.scripts=[{textContent:'var ytInitialData = {"contents":[{"reelWatchEndpoint":{"videoId":"0abcdefghi4"}},{"reelItemRenderer":{"videoId":"0abcdefghi5"}},{"videoRenderer":{"videoId":"NOTASHORT00"}},{"adSlotRenderer":{"reelWatchEndpoint":{"videoId":"BADAD000000"}}}]};'}];
const ids=yt.call().links;
check("mobile Shorts IDs come from anchors and posted Shorts renderers",ids.length===3&&[1,4,5].every(n=>ids.includes("https://m.youtube.com/shorts/0abcdefghi"+n)));
yt.d.scripts[0].textContent='var ytInitialData = bad json';
check('malformed script keeps other links',yt.call().links.length===1);
const mobile=fresh('https://m.youtube.com/shorts/0abcdefghi1');
mobile.btn.click=()=>{mobile.location.pathname='/shorts/0abcdefghi6'};
check('next updates a mobile Short ID',mobile.call("move","next").moved&&mobile.call().links.includes('https://m.youtube.com/shorts/0abcdefghi6'));
// Pass the output into the actual scanner. Changing an address alone is
// insufficient if the linked post is later discarded or rendered as a JPG.
function parse(addr,anchors=[],videos=[],photos=[]){
  const document={querySelector:()=>null, querySelectorAll:q=>q==="a[href]"?anchors:q==="video"?videos:q==="img"?photos:[]};
  const scan=new Function('document','location','return '+code('script').trim());
  return JSON.parse(scan(document,{href:addr}));
}
const cover=(href,n)=>{
  const a=anchor(href);a.textContent="";const img={naturalWidth:360,naturalHeight:640,src:'https://fixture.test/i'+n+'.jpg',localName:'img',getAttribute:()=>null,closest:q=>q==="a[href]"?a:null};
  a.querySelector=q=>q==="img"?img:null;return [a,img]
}
for(const training of [0,6,9]){
  const player=fresh();
  const ids=new Set();
  for(let turn=1;turn<=31;turn++){
    if(turn>1){
      // Automatic mode on a non-scrolling player falls back to the same guarded Next action.
      const advance=invoke('return '+code("advanceScript").trim(),{document:player.d,innerHeight:800,innerWidth:390});
      if(!advance)assert.ok(player.call('move','next').moved);
    }
    const result=parse(player.location.href,[],[player.media]);
    const actual=result.items.filter(r=>r.kind==='directVideo').map(r=>r.url);
    assert.deepEqual(actual,['https://fixture.test/v'+turn+'.mp4']);
    if(turn>training)ids.add(actual[0]);
  }
  check('actual parser reaches 31 unique clips, examples excluded: '+training,ids.size===31-training&&ids.has('https://fixture.test/v31.mp4'));
}
const rows=Array.from({length:13},(_,i)=>cover('https://fixture.test/odd/article'+i,i));
const anchors=rows.map(r=>r[0]),images=rows.map(r=>r[1]);
const playlist=parse('https://fixture.test/playlist?list=A',anchors,[],images);
check('playlist follows thirteen sibling cards and keeps their art as posters',playlist.items.length===13&&playlist.items.every((r,i)=>r.url===anchors[i].href&&r.linkedVideo&&r.kind!=='image'));
const direct=parse('https://fixture.test/feed',anchors,[],images);
check('unknown media cards go to the installed matcher',direct.matcherCards?.length===13);
globalThis.__pricoveryMode='linked';
const taught=parse('https://fixture.test/feed',anchors,[],images);
check('after teaching on one card all sibling cards resolve to full links',taught.items.length===13&&taught.items.every(r=>r.linkedVideo&&r.url.includes('/odd/')));
delete globalThis.__pricoveryMode;
const safePhoto=cover("https://fixture.test/photo.jpeg",14);
check('a genuine photo within a playlist is preserved',parse("https://fixture.test/playlist?list=A",[safePhoto[0]],[],[safePhoto[1]]).items.some(r=>r.kind==='image'&&r.url.endsWith('/photo.jpeg')));
const shelf=fresh("https://m.youtube.com/");
shelf.d.links=[anchor('/shorts/0abcdefghi1'),anchor('/shorts/0abcdefghi2')];
shelf.call("read","auto","shorts/*");
const mixed=parse(shelf.location.href,[...shelf.d.links,anchor('https://m.youtube.com/watch?v=0abcdefghi3')]);
check('a Shorts shelf never fills Tapes with unrelated homepage videos',mixed.items.length===2&&mixed.items.every(i=>i.url.includes('/shorts/')&&i.linkedVideo));
console.log(count+" continuation checks passed");

const checkpointPage=fresh();
checkpointPage.el.scrollHeight=4000;
check('restore the observed source position without clicking a control',
  checkpointPage.call('restore','auto','','',0,650).moved && checkpointPage.el.scrollTop===650 &&
    checkpointPage.media.currentSrc.endsWith('/v1.mp4'));
const locate=code('exactTape');
const page='https://fixture.test/feed';
const film='https://fixture.test/media/3.mp4';
const permalink='https://fixture.test/post/3';
let scrolled=0;
const card={};
const primary={localName:'video',currentSrc:film,isConnected:true,
  closest:s=>s.startsWith('article')?card:null,
  getBoundingClientRect:()=>({width:200,height:200,top:0,bottom:200,left:0,right:200}),
  scrollIntoView:()=>scrolled++};
const link={href:permalink,closest:primary.closest};
card.querySelectorAll=()=>[link];
function focus({rows=[primary],links=[link],expected=page,href=page,resource=film,post=permalink}={}){
  return invoke(locate,{expected,resource,post,focus:true,location:{href},innerWidth:390,innerHeight:800,
    document:{querySelectorAll:s=>s==='video,img'?rows:links}});
}
check('shadow locates the exact live tape',focus()===true&&scrolled===1);
check('recycled or ambiguous media cannot move the shadow',focus({rows:[primary,primary]})===false&&scrolled===1);
check('stale document cannot move the shadow',focus({href:page+'?changed=true'})===false&&scrolled===1);
card.querySelectorAll=()=>[{href:'https://fixture.test/post/other'}];
check('conflicting same-card post identity refuses a media match',focus()===false&&scrolled===1);
card.querySelectorAll=()=>[link];
check('a stable post link can rebind a refreshed stream',focus({resource:'https://fixture.test/expired.mp4'})===true&&scrolled===2);
