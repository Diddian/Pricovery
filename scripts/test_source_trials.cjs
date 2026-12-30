// Offline playback fixtures. Exercise the exact scripts passed to WebKit.
const fs=require('node:fs'),assert=require('node:assert/strict');
const source=fs.readFileSync(process.argv[2]||'Palladium/Views/ContentView.swift','utf8');
let count=0;
function check(name,yes){assert.ok(yes,name);console.log('PASS',name);count++}
function invoke(name,args={}){
  const script=source.split('static let '+name+' = #"""')[1]?.split('"""#')[0];
  assert.ok(script,'Missing '+name);
  return new Function(...Object.keys(args),script)(...Object.values(args));
}
let videos=[],links=[],requests=[],gate=false,button=null,clicks=0,plays=0;
const page=new URL('https://clips.test/'),origin=page.origin;
const rec={top:40,bottom:400,left:0,right:240,width:240,height:360};
const doc={querySelector:s=>gate?{}:null,elementFromPoint:()=>button,defaultView:{performance:{getEntriesByType:()=>requests.map(name=>({name}))}},
  querySelectorAll:s=>s==='video'?videos:s==='a[href]'?links:[]};
const args={origin,location:page,document:doc,innerWidth:390,innerHeight:800,getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})};
function player(id,src=''){
  const card={getAttribute:k=>k==='data-video-id'?id:null,querySelector:()=>null};
  return {isConnected:true,localName:'video',paused:true,readyState:0,muted:false,currentSrc:src,src,
    getBoundingClientRect:()=>rec,closest:s=>s.includes('[data-video-id]')?card:null,contains:()=>false,
    getAttribute:()=>null,querySelector:()=>null,querySelectorAll:()=>[],
    play(){plays++;this.paused=false;this.readyState=3;this.currentSrc||='https://cdn.test/full.mp4';return Promise.resolve()}};
}
const scanner=source.split('static let script = #"""')[1].split('"""#')[0].trim();
const readFeed=where=>JSON.parse(new Function('document','location','return '+scanner)(doc,where)).items;
const batch=()=>JSON.parse(invoke('inventory',{...args,trialBatch:true}));
const start=(manual=true)=>invoke('tryPlay',{...args,manual});
const v=player('a');videos=[v];v.poster='https://cdn.test/cover.jpg';
const before=batch();
check('Poster is not a playable source',Array.isArray(before.rows)&&!before.rows.length);
const prior=globalThis.__pricoveryEvidenceTargets;
check('Request muted playback of one visible video',start()==='attempt'&&plays===1&&v.muted&&v.playsInline);
requests.push(v.currentSrc);
const after=batch();
check('New player and related network evidence',after.rows.length===2&&after.rows[0].method.startsWith('resource:player:mp4:')&&after.rows[1].method.startsWith('resource:request:mp4:'));
check('Correlate the same URL with only one post',after.rows[0].post&&after.rows[0].post===after.rows[1].post);
check('Test snapshots leave inspector selection alone',globalThis.__pricoveryEvidenceTargets===prior);
check('Already playing video stays playing',start()==='playing'&&plays===1);
const rows=JSON.parse(invoke('inventory',args));
const playable=rows.find(item=>item.playing&&item.canUse);
const originalURL=v.currentSrc;
v.videoWidth=390;v.videoHeight=740;
doc.createElement=()=>({getContext:()=>({drawImage:()=>{}}),toDataURL:()=> 'data:image/jpeg;base64,abc'});
const sample=JSON.parse(invoke('inventory',{...args,actionIndex:playable.id,action:'preview'}));
check('Prefer video over readable canvas still',sample.url===originalURL&&!sample.frame);
check('Preview and test refer to the current exact inspector row',batch().rows[0].id===playable.id);
v.currentSrc='https://cdn.test/other.mp4';
check('Recycled video slot gets no old playback badge',batch().rows[0].id===-1&&invoke('inventory',{...args,actionIndex:playable.id,action:'preview'})==='');
v.currentSrc=originalURL;
check('Another origin receives no data',invoke('inventory',{...args,origin:'https://other.test',trialBatch:true})==='');
const same=player('a','https://cdn.test/full.mp4?token=new'),other=player('b','https://cdn.test/second.mp4');
videos=[v,same,other];
const ids=batch().rows.slice(0,3).map(r=>r.post);
check('Rotating credentials do not yield another post',ids[0]===ids[1]&&ids[1]!==ids[2]);
requests.push('https://cdn.test/unknown.mp4','https://127.0.0.1/x.mp4','https://private.local/x.mp4','http://cdn.test/x.mp4','https://cdn.test/preview.mp4');
check('Unattributed requests are never evidence of another post',batch().rows.find(r=>r.url.endsWith('/unknown.mp4'))?.post==='');
check('Filter unsafe, preview and local destinations',batch().rows.length===5);
videos=[v];v.mediaKeys={};
check('Protected players and their requests stay out',batch().rows.length===0&&start()==='protected');
v.mediaKeys=null;v.paused=true;requests=[v.currentSrc];
globalThis.__pricoveryFields=()=>({role:()=> 'preview',excluded:()=>false,field:()=>null,scope:()=>null,marked:new Map()});
check('Reappearing request cannot revive an excluded teaser',batch().rows.length===0&&start()==='tap');
delete globalThis.__pricoveryFields;
gate=true;check('Verification stays interactive',start()==='prompt'&&plays===1);gate=false;
videos=[];button={localName:'button',isConnected:true,getBoundingClientRect:()=>rec,closest:()=>null,getAttribute:k=>k==='aria-label'?'Play video':null,click:()=>clicks++,contains:()=>false};
check('No guessed clicks',start()==='tap'&&clicks===0);
globalThis.__pricoveryFields=()=>({marked:new Map([[button,'play']]),role:()=> 'play',excluded:()=>false});
check('Only explicit foreground test may use a labelled button',start(false)==='tap'&&clicks===0&&start()==='button'&&clicks===1);
button.form={};check('Never activate a form',start()==='tap'&&clicks===1);button.form=null;
button.getAttribute=()=> 'Subscribe';check('Changed button action fails closed',start()==='tap'&&clicks===1);
delete globalThis.__pricoveryFields;
const unplayable=player(null,'blob:https://clips.test/uuid');unplayable.paused=false;unplayable.readyState=4;
videos=[unplayable];requests=[];
check('Opaque website playback has no direct source',batch().opaque&&batch().playing&&batch().rows.length===0);
page.href='https://clips.test/watch?Id=1&token=dontkeep';
const postRow=batch().rows.find(x=>x.method.startsWith('resource:post:resolve:'));
check('Opaque player resolves a specific post without signed query values',postRow?.url==='https://clips.test/watch?Id=1'&&postRow.post==='post:/watch?Id=1');
page.href='https://clips.test/feed';
globalThis.__pricoveryFields=()=>({role:()=>'',excluded:()=>false,scope:()=>null,field:(v,k)=>k==='permalink'?{href:'/reels/246'}:null});
check('Learned inner post link identifies a player at a fixed page address',batch().rows[0]?.url==='https://clips.test/reels/246');
delete globalThis.__pricoveryFields;
const yt=new URL('https://m.youtube.com/shorts');
const ytArgs={...args,location:yt,origin:yt.origin};
const shorts=()=>JSON.parse(invoke('inventory',{...ytArgs,trialBatch:true}));
doc.querySelector=s=>s.includes('canonical')?{href:'https://www.youtube.com/shorts/00AbC1234xy?token=no'}:null;
const canonical=shorts().rows[0];
check('Mobile Shorts canonical keeps the active origin',canonical?.url==='https://m.youtube.com/shorts/00AbC1234xy');
const getCanonical=doc.querySelector;
doc.querySelector=s=>s==='body>main>video'?unplayable:getCanonical(s);
const visible=JSON.parse(invoke('inventory',{...ytArgs,focusPath:'body>main>video'})),resolving=visible.find(row=>row.via==='Resolve post');
check('Chosen layer identifies the post resolver and does not offer a stale blob preview',resolving?.picked&&visible.filter(x=>x.canPreview).length===1);
check('Preview offers a real stream lookup on a source-less player',resolving?.canUse&&resolving.canPreview&&JSON.parse(invoke('inventory',{...ytArgs,actionIndex:resolving.id,action:'preview'})).url===canonical.url);
doc.querySelector=()=>null;
unplayable.poster='https://i.ytimg.com/vi/abcdefgh123/hqdefault.jpg';
check('Player-specific Shorts artwork recovers a public ID',shorts().rows[0]?.url==='https://m.youtube.com/shorts/abcdefgh123');
check('A rotated item invalidates its old preview',invoke('inventory',{...ytArgs,actionIndex:resolving.id,action:'preview'})==='');
invoke('inventory',{...ytArgs,matchRule:canonical.method});
check('Saved rule follows the current post, never a blob URL',globalThis.__pricoveryStreams.urls[0]==='https://m.youtube.com/shorts/abcdefgh123');
globalThis.__pricoveryMedia=canonical.method;
const savedFeed=readFeed(yt);
check('A taught Shorts post reaches the feed as a resolvable link, never raw HTML in AVPlayer',savedFeed.some(item=>item.taught&&item.linkedVideo&&!item.kind&&item.url===globalThis.__pricoveryStreams.urls[0]));
delete globalThis.__pricoveryMedia;delete globalThis.__pricoveryStreams;
const rulesFor={...ytArgs,hidden:[],media:'',detail:false,detectPosts:true};
check('Automatic discovery requests a second pass for opaque players',invoke('applyRules',rulesFor)===true);
invoke('inventory',{...ytArgs,autoPosts:true});
const autoFeed=readFeed(yt);
check('Automatic feed uses the discovered ID before any site lesson',autoFeed.some(item=>item.linkedVideo&&item.url.endsWith('/shorts/abcdefgh123')&&!item.taught));
unplayable.currentSrc='https://cdn.test/videoplayback?range=12-400';
invoke('inventory',{...ytArgs,autoPosts:true});
check('One transport chunk is never treated as the whole video',!readFeed(yt).some(r=>r.kind==='directVideo'&&r.url.includes('videoplayback')));
unplayable.currentSrc='blob:https://m.youtube.com/abc';
delete globalThis.__pricoveryAutoPosts;
delete globalThis.__pricoveryMedia;
unplayable.mediaKeys={};
check('Protected players do not offer a fallback method',shorts().rows.length===0);
invoke('inventory',{...ytArgs,autoPosts:true});
check('Automatic discovery respects protected playback',globalThis.__pricoveryAutoPosts.urls.length===0);
delete globalThis.__pricoveryAutoPosts;
unplayable.mediaKeys=null;
delete unplayable.poster;
doc.querySelector=s=>s.includes('canonical')?{href:'https://youtube.com.foreign.test/shorts/abcdefgh123'}:null;
check('Reject unrelated canonical origin',shorts().rows.length===0);
doc.querySelector=s=>s.includes('itemprop="videoId"')?{content:'00AbC1234xy'}:null;
check('Player metadata can identify a Short with no src or public link',shorts().rows[0]?.url===canonical.url);
doc.querySelector=()=>null;
page.href='https://clips.test/';
const cardPlayer=player(null,'blob:https://clips.test/one'),cardLinks=[{href:'/post/123'}];
cardPlayer.closest=s=>s.includes('[data-video-id]')?{querySelectorAll:()=>cardLinks}:null;
videos=[cardPlayer];
check('Only one same-card permalink may supply the fallback',batch().rows[0]?.url==='https://clips.test/post/123');
cardLinks.push({href:'/post/456'});
check('Ambiguous neighbouring links cannot replace the selected player',batch().rows.length===0);
doc.defaultView.performance.getEntriesByType=()=>[{name:'https://video.test/path/manifest?id=42',contentType:'application/vnd.apple.mpegurl'},{name:'https://video.test/s.m4s',contentType:'video/mp4'}];
check('Extensionless HLS playlist is eligible, media chunks stay out',batch().rows.length===1&&batch().rows[0].method.includes(':m3u8:'));
doc.defaultView.performance.getEntriesByType=()=>[];
const hidden=player('hidden','https://cdn.test/offscreen.mp4');
hidden.getBoundingClientRect=()=>({...rec,top:850,bottom:1200});
videos=[hidden];check('No playback of offscreen videos',start()==='tap'&&hidden.paused);
const changed=player('c','https://cdn.test/safe.mp4');
videos=[changed];let restored=false;
changed.pause=()=>{changed.paused=true;restored=true};
let stopProbe;
args.setTimeout=fn=>{stopProbe=fn};
check('Muted automatic trials start once per player resource',start(false)==='attempt'&&changed.muted);
stopProbe();
check('Automatic probe pauses and restores mute',restored&&!changed.muted&&start(false)==='tried');
changed.currentSrc='https://cdn.test/changed.mp4';
check('Reused player may try another source',start(false)==='attempt');
stopProbe();
const reject=player('deny','https://cdn.test/no.mp4');
reject.play=()=>{throw new Error('gesture required')};
videos=[reject];
check('Blocked playback falls back to user tap and original audio',start()==='tap'&&!reject.muted);
videos=[player(null,'https://cdn.test/one.mp4')];requests=[];
page.href='https://clips.test/video?Id=1&token=secret';
const post=batch().rows[0].post;page.search='?Id=2';
check('Case-insensitive ID and no unrelated query',post&&!post.includes('secret')&&post!==batch().rows[0].post);
page.href='https://clips.test/';
check('Generic homepage gives no repeatability credit',batch().rows[0].post==='');
// A recycled player, a dismissible interruption and a hard stop, using the
// same policy, inventory, scrolling and discovery scripts as the app.
const policy=source.split('static let overlayPolicy = #"""')[1].split('"""#')[0];
const decide=new Function('document','location','getComputedStyle','filterEnabled','scanPrompts','return '+policy.trim());
const closePrompt=(text,label,options={})=>{
  let calls=0;
  const btn={innerText:options.icon?'':label,disabled:!!options.disabled,form:options.form,
    closest:()=>options.link?{}:null,getAttribute:k=>k==='aria-label'&&options.icon?label:null,
    getClientRects:()=>[1],click:()=>{calls++}};
  const box={innerText:text,getClientRects:()=>[1],matches:()=>false,querySelector:()=>options.input?{}:null,
    querySelectorAll:()=>[btn]};
  const run=()=>decide({querySelectorAll:()=>[box],querySelector:()=>null},page,args.getComputedStyle,options.enabled!==false,options.scan!==false);
  const code=run();
  if(options.repeat)run();
  return [code,calls];
};
check('Optional login X closes once in an active scan',String(closePrompt('Log in to get the full experience','Close',{icon:true,repeat:true}))==='5,1');
check('Dismiss without signing in',String(closePrompt('Sign in for more recommendations','Not now'))==='5,1');
check('Site language and X label alternatives',String(closePrompt('Anmelden für Empfehlungen','Schließen'))==='5,1'&&String(closePrompt('登入以獲得更多推薦','×'))==='5,1');
for(const [text,label,opts] of [
  ['Sign in to continue','Close'],['Sign in to verify your age','X'],['Log in to watch','Close'],
  ['Log in for recommendations','Continue'],['Login','Close',{form:{}}],['Log in','Close',{input:true}],
  ['Login','Close',{link:true}],['Log in','X',{disabled:true}],['Log in','Close',{enabled:false}],
  ['Sign in','Close',{scan:false}],['Log in and accept cookies','Close'],['Log in or subscribe to read','Cancel']
])check('Require a real user action for '+text+' '+label+' '+Object.keys(opts||{}),String(closePrompt(text,label,opts))==='3,0');
delete globalThis.__pricoveryDismissals;
const move=source.split('static let advanceScript = #"""')[1].split('"""#')[0];
const scroll=new Function('document','innerWidth','innerHeight','getComputedStyle','return '+move.trim());
const scroller={clientHeight:800,scrollHeight:7200,scrollTop:0,scrollBy({top}){this.scrollTop+=top;}};
doc.scrollingElement=scroller; button=null;
const reusable=player('seed','https://cdn.test/clip0.mp4');
videos=[reusable];requests=[];page.href='https://clips.test/feed';
const rule=batch().rows[0].method;
globalThis.__pricoveryMedia=rule;
const found=new Set();
for(let i=0;i<7;i++){
  if(i===3)check('A fourth-post promotion can be dismissed',closePrompt('Login for recommendations','Close')[1]===1);
  if(i>0)assert.ok(scroll(doc,390,800,()=>({scrollSnapType:'y mandatory'})));
  reusable.currentSrc=reusable.src='https://cdn.test/clip'+i+'.mp4';
  invoke('inventory',{...args,matchRule:rule});
  for(const item of readFeed(page))if(item.taught&&item.kind==='directVideo')found.add(item.url);
}
check('One saved method recognizes seven different posts in the same slot',found.size===7);
const reverse=new Function('document','innerWidth','innerHeight','getComputedStyle','reverseStep','return '+move.trim());
const was=scroller.scrollTop;
check('Search can move backward to compare a previous position',reverse(doc,390,800,()=>({scrollSnapType:'y mandatory'}),true)&&scroller.scrollTop===was-800);
delete globalThis.__pricoveryStreams;delete globalThis.__pricoveryMedia;
// Mobile Shorts can mount the real player after the user touches the preview.
const beforeQuery=doc.querySelectorAll;
videos=[];links=[];requests=[];yt.href='https://m.youtube.com/shorts';
const movieID='F0ooBar1234';
const byline={isConnected:true,localName:'img',closest:()=>null,getAttribute:()=>null,
   currentSrc:'https://i.ytimg.com/vi/'+movieID+'/hqdefault.jpg'};
const buttonForShort={isConnected:true,localName:'button',form:null,disabled:false,
   closest:()=>null,getBoundingClientRect:()=>rec,getAttribute:k=>k==='aria-label'?'Play video':null,
   click(){videos=[player(null,'blob:https://m.youtube.com/movie')];videos[0].readyState=3;videos[0].paused=false;}};
doc.querySelectorAll=s=>s.includes('ytp-large-play-button')?[buttonForShort]:s.includes('ytm-reel-item-renderer img')?[byline]:beforeQuery(s);
button=buttonForShort;
const early=shorts();
check('Shorts poster offers a post method before a player exists',early.rows.some(r=>r.url===yt.origin+'/shorts/'+movieID&&r.method.startsWith('resource:post:resolve:')));
check('Background retries never click a play button',invoke('tryPlay',{...ytArgs,manual:false})==='tap'&&!videos.length);
check('Foreground Find streams can start an unambiguous platform Play control',invoke('tryPlay',{...ytArgs,manual:true})==='button'&&videos.length===1);
videos[0].poster=byline.currentSrc;
check('After Play the real post appears with no blob promoted to a stream',shorts().playing&&shorts().rows.every(r=>!r.url.startsWith('blob:'))&&shorts().rows.some(r=>r.playing&&r.url.endsWith(movieID)));
videos=[];button=null;
invoke('inventory',{...ytArgs,autoPosts:true});
check('Fresh scans can recover a poster-only Short as a linked post',readFeed(yt).some(r=>r.linkedVideo&&r.url.endsWith(movieID)));
invoke('inventory',{...ytArgs,matchRule:early.rows[0].method});
globalThis.__pricoveryMedia=early.rows[0].method;
check('The taught post method survives a fresh poster-only page',readFeed(yt).some(r=>r.taught&&r.linkedVideo&&r.url.endsWith(movieID)));
delete globalThis.__pricoveryMedia;delete globalThis.__pricoveryStreams;
byline.currentSrc='https://avatars.test/vi/'+movieID+'/fake.jpg';
check('A lookalike thumbnail origin cannot generate a YouTube post',!shorts().rows.length);
doc.querySelectorAll=beforeQuery;
// R4. Use only visible media controls and hold onto identity across full navigations.
{
  const starts=()=>invoke('tryPlay',{...args,manual:true});
  const rect=()=>rec;
  const wrapper={querySelector:q=>q.includes('video')?{}:null};
  let hit=0,hidden=false;
  const play={localName:'button',isConnected:true,disabled:false,form:null,contains:()=>false,getBoundingClientRect:rect,
      getAttribute:k=>k==='aria-label'?'Play video':null,closest:q=>q.includes('[data-player]')?wrapper:null,
      click(){hit++}};
  const controls=[play];
  doc.querySelectorAll=q=>q.includes('button[aria-label]')?controls:beforeQuery(q);
  doc.elementFromPoint=()=>hidden?{}:play;
  videos=[];requests=[];page.href='https://clips.test/watch?Id=1';
  check('Player control works on a non-YouTube host',starts()==='button'&&hit===1);
  check('The scanner never presses a generic control in the background',start(false)==='tap'&&hit===1);
  hidden=true;check('Obscured controls need a real tap',starts()==='tap'&&hit===1);hidden=false;
  play.form={};check('No generic form submission',starts()==='tap'&&hit===1);play.form=null;
  play.closest=()=>null;check('No button click outside a media player',starts()==='tap'&&hit===1);
  play.closest=q=>q.includes('[data-player]')?wrapper:null;
  play.getAttribute=k=>k==='aria-label'?'Subscribe to play':null;
  check('Do not press an ambiguous Play action',starts()==='tap'&&hit===1);
  play.getAttribute=()=>null;play.textContent='Start';
  check('Start without a media action is ambiguous',starts()==='tap'&&hit===1);
  play.textContent='Play';
  check('A text-only Play button inside a player can be used',starts()==='button'&&hit===2);
  doc.querySelectorAll=beforeQuery;doc.elementFromPoint=()=>null;
}
// Manual play on two full-page links with no scrollable feed. A JS player
// reuses the same object. Back and navigation provide the only change.
{
  const actor=player(null);
  actor.currentSrc=actor.src='blob:https://clips.test/manual';
  actor.paused=false;actor.readyState=3;
  videos=[actor];requests=[];links=[];
  page.href='https://clips.test/video?Id=11&token=secret';
  const one=batch().rows.find(r=>r.playing);
  check('Current full-page player resolves the first post, with no transient token',one?.url==='https://clips.test/video?Id=11');
  page.href='https://clips.test/list';videos=[];
  check('Back to a list does not invent an active player',!batch().rows.some(r=>r.playing));
  page.href='https://clips.test/video?Id=22';videos=[actor];
  const two=batch().rows.find(r=>r.playing);
  check('A tap into the next page has its own identity using the same method',two?.url===page.href&&two?.method===one.method);
  page.href='https://clips.test/watch?Id=33';
  actor.src=actor.currentSrc='https://cdn.test/now.m3u8';
  check('Playing now accepts a real playlist without a scroll',batch().rows.some(r=>r.url===actor.currentSrc&&r.playing));
  actor.mediaKeys={};
  check('No protected player transfer during manual discovery',!batch().rows.length);
  actor.mediaKeys=null;actor.src=actor.currentSrc='blob:https://clips.test/b';
  videos=[actor];page.href='https://clips.test/feed';
  requests=['https://cdn.test/slice.ts','https://cdn.test/first.m4s','https://cdn.test/right.m3u8','https://cdn.test/p.mp4?range=123'];
  doc.defaultView.performance.getEntriesByType=()=>requests.map(name=>({name}));
  const opaque=batch();
  check('The stream behind an opaque player can be reviewed',opaque.opaque&&opaque.playing&&opaque.rows.some(r=>r.url.endsWith('right.m3u8')));
  check('A request is not proof of playback and fragments stay out',opaque.rows.length===1&&!opaque.rows[0].playing);
  requests=[];videos=[];yt.href='https://m.youtube.com/watch?v='+movieID+'&feature=share';
  const watch='https://m.youtube.com/watch?v='+movieID;
  check('A normal watch page is not rewritten as a Short',shorts().rows.some(r=>r.url===watch));
  invoke('inventory',{...ytArgs,autoPosts:true});
  check('Fresh normal watch page yields the same URL before play',readFeed(yt).some(r=>r.linkedVideo&&r.url===watch));
  delete globalThis.__pricoveryAutoPosts;
}
const handoff=source.split('private struct BrowserFeed {')[1]?.split('\n}')[0]||'';
const handoffStart=source.split('func startBrowserFeed(')[1].split('private func scanSavedFeed(')[0];
const scanSaved=source.split('private func scanSavedFeed(')[1].split('func acceptFeedResults(')[0];
check('Only the explicit add action imports a reviewed item without saving a lesson',handoff.includes('let page: URL')&&handoff.includes('let reviewed: ReviewedFeed')&&handoffStart.indexOf('if request.itemOnly')<handoffStart.indexOf('rememberLesson(')&&source.includes('Button("Add this post to Tapes"'));
check('New feeds rescan immediately and follow additional pages',scanSaved.includes('await scanner.begin(')&&scanSaved.includes('await scanner.more(profile:profile,goal:goal')&&scanSaved.includes('publish(request.reviewed.rows)'));
check('A verified lesson can retain the tested cursor for the same source and session',scanSaved.includes('request.verifiedCursor.flatMap')&&scanSaved.includes('canHandOff(page,profile:profile,signedIn:authorized)')&&scanSaved.includes('reusing:cursor')&&scanSaved.includes('if cursor == nil'));
check('Explore gets a first decoded video frame even after a placeholder was shown',source.includes('captureFirstFrame(')&&source.includes('model.earlyFrame(clip)')&&source.includes('model.players[clip.id]'));
const library=source.split('struct PricoveryBookmarkList:')[1];
check('Likes and bookmarks use the two-column gallery',library.includes('savedGrid')&&library.includes('if section == "Bookmarks"')&&library.includes('store.collections.likes'));
check('Lessons are reachable from Settings and from the site',source.includes('PricoveryLessons(profile:owner')&&source.includes('PricoveryLessons(profile:profileID'));
check('Test playback uses actual video frames and explicit saving',source.includes('AVPlayerItemVideoOutput')&&source.includes('Preview this method')&&source.includes('Button("Stage site lesson")')&&source.includes('batch.freshReviewedIDs.count == 3')&&source.includes('receipt.valid')&&source.includes('save(.teach,pairs:pairs)')&&source.includes('result == .video')&&source.includes('Button("Add this post to Tapes"')&&source.includes('Discard other tests'));
const tile=library.split('private func savedTile(')[1].split('private func savedGrid(')[0];
check('Only bookmarks show titles on tiles',tile.includes('if section == "Bookmarks"')&&tile.split('Text(entry.title)').length===2&&!tile.includes('entry.saved'));
check('Preview uses a real player, cancellation and still-only fallback',source.includes('VideoPlayer(player:motion.player)')&&source.includes('Still image only')&&source.includes('motion.reset()')&&source.includes('testAfterPreview'));
check('Tests cannot create saved sources',!source.split('private final class PricoverySourceTrial:')[1].split('private struct PricoveryNativeTeaching:')[0].match(/SitePrivacy\.save\(|onLesson\(|onCollect\(|\.rememberLesson\(|temporaryCookieFile/));
check('Shared stream resolution reaches inspector, picker, trials and feed',source.includes('func browserStreams(')&&source.includes('await model.browserStreams(')&&source.includes('await motion.sample(')&&source.includes('await probe.sample(')&&source.includes('rules:rules,preferred:choice.url')&&source.includes('rules:rules,preferred:match.url')&&source.includes('onDismiss:inspectorClosed')&&source.includes('draft:next.rules,preferred:next.preferred')&&source.includes('method.played.contains($0.token)')&&source.includes('inspect(findStream:true,focus:focus)'));
console.log(count+' source and connection checks passed');
