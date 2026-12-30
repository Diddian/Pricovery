// Production WebKit scripts exercised against an offline changing feed. No accounts or network.
const fs=require('node:fs'),assert=require('node:assert/strict');
const src=fs.readFileSync('Palladium/Views/ContentView.swift','utf8');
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
check('unlabelled page reproduces wrong candidate',has(rows(),'paid1.mp4'));
const path=call('picker',{px:.5,py:.5,media:true,fieldRole:'controls'});
check('a label picks the layer I touched',globalThis.__pricoveryTarget===overlay);
const imagePath='body>main:nth-of-type(1)>article:nth-of-type(1)>img:nth-of-type(1)';
const userPath=post+'>img:nth-of-type(1)';
selectors[imagePath]=[a.avatar];
globalThis.__pricoveryTarget=a.avatar;
globalThis.__pricoveryTargetValue=a.avatar.src;
const roleArgs={selector:imagePath,role:'avatar',fields:{[post]:'post'}};
check('generalize the post only, keep the exact image position',call('labelSelection',roleArgs)===userPath);
check('reject an image as a full video',call('labelSelection',{...roleArgs,role:'video'})==='');
globalThis.__pricoveryTargetValue='earlier';
check('refuse a stale label',call('labelSelection',roleArgs)==='');
check('load a page map',call('loadLayout',{fields}));
globalThis.__pricoveryConditionalRelated=true;const feed=rows();
for(const [i,n] of [[1,a],[2,b]]){
  const x=feed.find(e=>e.url===n.v.currentSrc);
  check('exact video with its own creator, caption, poster and link '+i,x&&x.creator==='@astro_'+i&&
    x.caption==='Caption '+i&&x.thumbnail===n.cover.src&&x.postLink===n.perma.href);
}
check('single verified player takes the place of its own thumbnail link',feed.filter(x=>x.postLink===a.perma.href||x.url===a.perma.href).length===1);
check('never treat a role as proof that everything else is content',!feed.some(x=>/avatar|poster|tiny|paid|button/.test(x.url)));
check('genuine unrelated photo kept',has(feed,'scenery.jpg'));
check('normal queue excludes labelled related links',!has(feed,'alpha')&&!has(feed,'beta'));
globalThis.__pricoveryRelatedRequest=true;const similar=rows();globalThis.__pricoveryRelatedRequest=false;
check('related branch discovers safe links only',has(similar,'alpha')&&has(similar,'beta')&&!has(similar,'logout')&&!has(similar,'foreign'));
call('advanceScript');check('normal refill leaves related strip still',rail.scrollLeft===0);
check('explicit related advance moves taught strip',call('advanceScript',{relatedOnly:true})&&rail.scrollLeft>0);
globalThis.__pricoveryConditionalRelated=false;check('single direction or ordinary source keeps existing related discovery',has(rows(),'alpha'));
const list=JSON.parse(call('inventory')), v=list.find(x=>x.role==='video'), ad=list.find(x=>x.role==='ad');
check('covered player visible in inspector',v?.covered&&v.playing&&v.canUse);
check('ad cannot be taught',ad&&!ad.canUse);
check('connected field summary reveals roles, not names',v.connected.length===4 && !JSON.stringify(list).includes('@astro_'));
check('list does not include raw URLs',!JSON.stringify(list).includes('https:'));
const request=list.find(x=>x.via==='Already requested' && x.canUse);
check('request can be previewed by explicit selection',JSON.parse(call('inventory',{actionIndex:request.id,action:'preview'})).url===uri('r2.mp4'));
requests.push({name:uri('another.mp4')});
check('request order may change but the preview identity cannot',JSON.parse(call('inventory',{actionIndex:request.id,action:'preview'})).url===uri('r2.mp4'));
requests.pop();
check('wrong action never opens or teaches',call('inventory',{actionIndex:request.id,action:'wrong'})==='');
a.v.currentSrc=uri('new.mp4');a.caption.textContent='Updated';a.perma.href=uri('detail?id=77');
check('stale preview rejected',call('inventory',{actionIndex:v.id,action:'preview'})==='');
check('same-page media and backlink changes',rows().some(x=>x.url===a.v.currentSrc&&x.caption==='Updated'&&x.postLink===a.perma.href));
a.v.mediaKeys={};
check('protected player never exposes a preview or lesson',!JSON.parse(call('inventory')).some(x=>x.kind==='Protected'&&(x.canPreview||x.canUse)));
a.v.mediaKeys=null;
a.v.currentSrc='blob:https://feed.test/123';
const linked=rows().find(x=>x.url===a.perma.href);
check('opaque in-page player resolves the linked post rather than a site root',linked?.creator==='@astro_1' && linked.caption==='Updated');
a.v.currentSrc=uri('new.mp4');
const saved=loc.href;
loc.search='?id=99';
check('labels cannot follow an unverified same-document navigation',globalThis.__pricoveryFields()===null);
loc.href=saved;
check('removing lessons restores automatic scanning',call('loadLayout',{fields:{}})&&has(rows(),'paid1.mp4'));
const headingPath=post+'>h2:nth-of-type(1)';
const heading=tag(make('h2',a.v.parentElement,{textContent:'Unique video title on this page'}),'title',headingPath);
const tagPath=post+'>li:nth-of-type(1)';
tag(make('li',a.v.parentElement,{textContent:'#railways, #night'}),'tag',tagPath);
check('labels supply an actual video title and tags',call('loadLayout',{fields})&&rows().some(x=>
  x.url===a.v.currentSrc&&x.title===heading.textContent&&x.tags.includes('#railways')&&x.tags.includes('#night')));
const visibleTextDoc={...doc,querySelectorAll:()=>[heading]};
const suggestions=JSON.parse(call('textLabelCandidates',{document:visibleTextDoc,getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})}));
check('page text chooser can read text without a visual hit',suggestions.length===1&&suggestions[0].text===heading.textContent);
const queryRows = JSON.parse(call('textLabelCandidates',{document:visibleTextDoc,searchText:'  UNIQUE  video  ',getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})}));
check('typed visible text finds an exact DOM target without a hit test',queryRows.length===1&&queryRows[0].text===heading.textContent);
check('typed text excludes nonmatching elements',JSON.parse(call('textLabelCandidates',{document:visibleTextDoc,searchText:'unrelated',getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})})).length===0);
check('typed text never selects invisible element',JSON.parse(call('textLabelCandidates',{document:visibleTextDoc,searchText:'unique',getComputedStyle:()=>({display:'none',visibility:'visible',opacity:'1'})})).length===0);

selectors[suggestions[0].selector]=[heading];
check('text picker can save video title structurally',call('labelSelection',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,role:'title',fields
})===headingPath);
check('typed text confirmation rejects changed same-origin page',call('labelSelection',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,expectedPage:loc.href+'?stale=1',role:'binding',fields
})==='');
check('typed binding confirms actual same-page post match text without clicking overlay',call('labelSelection',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,expectedPage:loc.href,role:'binding',fields
})===headingPath);

const outline = call('outlineInspectionCandidate',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,expectedPage:loc.href,
  getComputedStyle:()=>({display:'block',visibility:'visible'})
});
check('element slider outlines the scanned text target',JSON.parse(outline).selector===suggestions[0].selector&&
  JSON.parse(outline).height>0&&globalThis.__pricoveryTarget===heading);
heading.textContent='The page recycled this heading';
check('text picker rejects recycled text',call('labelSelection',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,role:'title',fields
})==='');
check('element slider refuses changed pages or recycled elements',call('outlineInspectionCandidate',{
  selector:suggestions[0].selector,expectedText:suggestions[0].text,expectedPage:loc.href,
  getComputedStyle:()=>({display:'block',visibility:'visible'})
})==='');
loc.href='https://m.youtube.com/shorts/abcdefghijk';
globalThis.__pricoveryMedia=userPath;
check('legacy image lesson cannot turn a Short with a player into a photo',!rows().some(x=>x.url.includes('avatar')));
check('explicit photo post remains possible in a mixed feed',call('loadLayout',{origin:loc.origin,fields:{[userPath]:'photo'}})&&rows().some(x=>x.url.includes('avatar')&&x.kind==='image'));
console.log(count+' role and inspection checks passed');
// Build 23: explicitly taught title can join separate wrappers without whitespace.
loc.href='https://feed.test/';
globalThis.__pricoveryMedia='';globalThis.__pricoveryMode='auto';
all.splice(0,all.length);for(const k of Object.keys(selectors))delete selectors[k];for(const k of Object.keys(fields))delete fields[k];
const galleryRoot=make('main',body);
const photoRoot=make('article',galleryRoot), videoRoot=make('article',galleryRoot);
const pTitle=make('h2',photoRoot,{textContent:'廣東話鍵盤示範'}),vTitle=make('h2',videoRoot,{textContent:'廣東話鍵盤示範'});
const pNode=make('img',photoRoot,{src:uri('split-cover.jpg'),naturalWidth:480,naturalHeight:720});
const vNode=make('video',videoRoot,{currentSrc:uri('split-full.mp4'),videoWidth:540,videoHeight:920,controls:true});
const rolePath='body>main>article>h2';selectors[rolePath]=[pTitle,vTitle];fields[rolePath]='title';
const coverPath='body>main>article>img';selectors[coverPath]=[pNode];fields[coverPath]='thumbnail';
const videoPath='body>main>article>video';selectors[videoPath]=[vNode];fields[videoPath]='video';
call('loadLayout',{fields});
let pairRows=rows(),split=pairRows.find(x=>x.url===vNode.currentSrc);
check('short CJK explicitly taught title joins differently positioned thumbnail and video',split?.thumbnail===pNode.src&&split.previewURLs?.includes(pNode.src)&&!has(pairRows,'split-cover.jpg'));
check('typed title survives into canonical feed row, absent description is not fabricated',split?.title===vTitle.textContent&&split.labelledTitle===true&&!split.caption);
const view=()=>{globalThis.__pricoveryLiveCheck=true;try{return JSON.parse(call('script'))}finally{delete globalThis.__pricoveryLiveCheck}};
let visible=view();
check('current-post check uses scanner title, real paired cover and no description',visible.title===vTitle.textContent&&visible.description===null&&visible.video===true&&visible.thumbnail===true&&visible.status==='Paired to observed video');
// Move current viewport to a second independent labelled post and recompute, not stale prior results.
const otherRoot=make('article',galleryRoot),otherTitle=make('h2',otherRoot,{textContent:'第二段影片'});
const otherVideo=make('video',otherRoot,{currentSrc:uri('next-video.mp4'),videoWidth:540,videoHeight:920,controls:true});
selectors[rolePath].push(otherTitle);selectors[videoPath].push(otherVideo);
const outside=()=>({left:0,top:-600,right:300,bottom:-100,width:300,height:500});
pNode.getBoundingClientRect=outside;vNode.getBoundingClientRect=outside;
visible=view();check('next viewport check reports newly visible post',visible.title===otherTitle.textContent&&visible.video===true&&!visible.thumbnail);
// Repeated titles must not select one out of multiple videos. Explicit real photos remain photos even with identical title.
otherTitle.textContent=vTitle.textContent;
pairRows=rows();split=pairRows.find(x=>x.url===vNode.currentSrc);
check('duplicate taught titles cannot silently associate a cover',!split?.previewURLs?.includes(pNode.src));
selectors[coverPath]=[pNode];fields[coverPath]='photo';call('loadLayout',{fields});
check('explicit original photo protected even with matching title',rows().some(x=>x.url===pNode.src&&x.kind==='image'));
console.log(count+' role and inspection checks passed including live teaching');
const aliasPath='body>main>article>h2:nth-of-type(1)';selectors[aliasPath]=[otherTitle];fields[aliasPath]='title';call('loadLayout',{fields});
check('multiple selectors pointing at same title do not create false ambiguity',view().title===otherTitle.textContent);
const conflictingTitle=make('h3',otherRoot,{textContent:'Different label'}),conflictPath='body>main>article>h3';selectors[conflictPath]=[conflictingTitle];fields[conflictPath]='title';call('loadLayout',{fields});
check('distinct taught titles in one card expose ambiguity instead of guessing',view().status==='Ambiguous labels: title'&&view().title==='');
console.log(count+' role and inspection checks passed including live teaching and label conflicts');
// Three-layer trace uses the same canonical scanner row and reports raw evidence separately.
otherTitle.textContent='第二段影片';fields[coverPath]='thumbnail';delete fields[conflictPath];call('loadLayout',{fields});
visible=view();check('trace includes exact canonical scanner row, not a title-only match',visible.candidate.url===otherVideo.currentSrc&&visible.title==='第二段影片');
check('trace distinguishes current raw video, labelled title and absent thumbnail',visible.rawRole==='video'&&visible.rawVideo===true&&visible.rawThumbnail===false&&visible.matchedRoles.includes('title'));
console.log(count+' role and inspection checks passed including diagnostic trace');
// B23 device screenshot: a div-only feed, absolute selectors changing only the
// repeated div index; an image overlays an actual playing video.
all.splice(0,all.length);for(const k of Object.keys(selectors))delete selectors[k];for(const k of Object.keys(fields))delete fields[k];
const b24main=make('main',body),outer=make('div',b24main),b24list=make('div',outer);
const prefix='body>main:nth-of-type(1)>div:nth-of-type(1)>div:nth-of-type(2)>div';
function b24Card(i,video=true){
 const root=make('div',b24list),label=make('p',root,{textContent:'貼文 '+i});
 const image=make('img',root,{src:uri('b24-cover'+i+'.jpg'),naturalWidth:480,naturalHeight:720,
   getBoundingClientRect:()=>({left:0,top:100,right:400,bottom:700,width:400,height:600})});
 const player=video?make('video',root,{currentSrc:uri('b24-video'+i+'.mp4'),controls:true,videoWidth:540,videoHeight:920,paused:false,readyState:4,
   getBoundingClientRect:()=>({left:0,top:80,right:380,bottom:650,width:380,height:570})}):null;
 selectors[prefix+':nth-of-type('+i+')>p:nth-of-type(1)']=[label];return {root,label,image,player};
}
const b24cards=[b24Card(1),b24Card(2),b24Card(3),b24Card(4),b24Card(5,false)];
const groupPath=prefix+'>p:nth-of-type(1)';selectors[groupPath]=b24cards.map(x=>x.label);
fields[prefix+':nth-of-type(1)>p:nth-of-type(1)']='caption';
fields[prefix+':nth-of-type(2)>p:nth-of-type(1)']='title';
fields[prefix+':nth-of-type(3)>p:nth-of-type(1)']='title';
call('loadLayout',{fields});
const b24Layout=globalThis.__pricoveryFields();
check('screenshot absolute labels attach to their real div-only post/player',b24Layout.field(b24cards[1].player,'title')===b24cards[1].label&&b24Layout.field(b24cards[2].player,'title')===b24cards[2].label);
check('repeat evidence generalizes title on unseen sibling without overwriting existing caption',b24Layout.field(b24cards[3].player,'title')===b24cards[3].label&&b24Layout.field(b24cards[0].player,'caption')===b24cards[0].label&&!b24Layout.field(b24cards[0].player,'title'));
let b24Rows=rows();check('production canonical feed carries learned title on unseen post',b24Rows.some(x=>x.url===b24cards[3].player.currentSrc&&x.title===b24cards[3].label.textContent&&x.labelledTitle));
for(const c of b24cards){c.image.getBoundingClientRect=outside;if(c.player)c.player.getBoundingClientRect=outside;}
const active=b24cards[3];active.image.getBoundingClientRect=()=>({left:0,top:100,right:400,bottom:700,width:400,height:600});active.player.getBoundingClientRect=()=>({left:0,top:80,right:380,bottom:650,width:380,height:570});
let b24check=view();check('Check current post chooses actual visible active video, not centered cover',b24check.video===true&&b24check.candidate.url===active.player.currentSrc&&b24check.title===active.label.textContent&&b24check.matchedRoles.includes('title'));
active.image.getBoundingClientRect=outside;active.player.getBoundingClientRect=()=>({left:0,top:0,right:380,bottom:180,width:380,height:180});b24cards[4].image.getBoundingClientRect=()=>({left:0,top:100,right:400,bottom:700,width:400,height:600});
b24check=view();check('off-center video cannot steal a real visible photo post',!b24check.video&&b24check.candidate.url===b24cards[4].image.src);
const textOnly=make('div',b24list),detached=make('p',textOnly,{textContent:'Not a post'});selectors[groupPath].push(detached);
const multi=make('div',b24list),multiLabel=make('p',multi,{textContent:'Ambiguous'});make('video',multi,{currentSrc:uri('multi1.mp4')});make('video',multi,{currentSrc:uri('multi2.mp4')});selectors[groupPath].push(multiLabel);
const inferred=globalThis.__pricoveryFields();check('text-only and multi-player siblings cannot receive invented post roles',!inferred.scope(detached)&&!inferred.scope(multiLabel)&&!inferred.role(detached)&&!inferred.role(multiLabel));
console.log(count+' role and inspection checks passed including device boundary reproduction');
// Build 25: actual text audit survives absent media and distinguishes each saved
// selector from inferred current-card content; no literal text gets persisted.
for(const c of b24cards){c.label.getBoundingClientRect=outside;c.image.getBoundingClientRect=outside;if(c.player)c.player.getBoundingClientRect=outside;}
active.player.getBoundingClientRect=()=>({left:0,top:80,right:380,bottom:650,width:380,height:570});
active.label.getBoundingClientRect=()=>({left:0,top:300,right:300,bottom:360,width:300,height:60});
b24cards[1].label.getBoundingClientRect=()=>({left:0,top:10,right:300,bottom:60,width:300,height:50});
const absentRule='body>main:nth-of-type(1)>div:nth-of-type(9)>p:nth-of-type(1)';fields[absentRule]='binding';call('loadLayout',{fields});
let textReport=view();
check('actual live text audit reports inferred current title and distinguishes visible other-post saved title',textReport.textAudit?.some(x=>x.inferred&&x.current&&x.text===active.label.textContent)&&textReport.textAudit?.some(x=>!x.inferred&&!x.current&&x.status==='Visible, other post'&&x.text===b24cards[1].label.textContent));
check('missing selector and offscreen labels are explicit; hidden text not exposed',textReport.textAudit?.some(x=>x.path===absentRule&&x.status==='No match')&&textReport.textAudit?.some(x=>x.status==='Off-screen or hidden'&&!x.text));
active.player.getBoundingClientRect=outside;
for(const c of b24cards)if(c.player)c.player.getBoundingClientRect=outside;
for(const v of all.filter(x=>x.localName==='video'||x.localName==='img'))v.getBoundingClientRect=outside;
textReport=view();check('current text remains inspectable even when no media was extracted',textReport.status==='No extracted media in view'&&textReport.textAudit?.some(x=>x.visible&&x.text===active.label.textContent&&x.status==='Visible, post not identified'));
const exactTitleSelector=prefix+':nth-of-type(2)>p:nth-of-type(1)';
const previewArgs={selector:exactTitleSelector,expectedPage:loc.href,getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})};
const staged=JSON.parse(call('previewLabelText',previewArgs));
check('visual text staging reads actual value before changing any role',staged.text===b24cards[1].label.textContent&&staged.selector===exactTitleSelector&&fields[exactTitleSelector]==='title');
check('explicit confirmation validates actual staged text',!!call('labelSelection',{...previewArgs,role:'title',fields,expectedText:staged.text}));
b24cards[1].label.textContent='Recycled post';
check('recycled visible text cannot be confirmed after staging',call('labelSelection',{...previewArgs,role:'title',fields,expectedText:staged.text})==='');
console.log(count+' role and inspection checks passed including actual text and stage confirmation');
// Build 25 follow-up: validate a staged role against a draft layout without
// changing the previously installed one. Title-only evidence needs no video.
let oldLayout=globalThis.__pricoveryFields;
const draftFields={...fields};
const candidateText=b24cards[1].label.textContent;
const roleArgs25={selector:exactTitleSelector,expectedPage:loc.href,role:'title',fields:draftFields,expectedText:candidateText,getComputedStyle:()=>({display:'block',visibility:'visible',opacity:'1'})};
const draftValidate=(args)=>{const previous=globalThis.__pricoveryFields;try{call('loadLayout',{fields:args.fields});return call('validateDraftLabel',args)}finally{globalThis.__pricoveryFields=previous}};
check('live title-only draft passes without paired video; prior active layout restored',draftValidate(roleArgs25)===true&&globalThis.__pricoveryFields===oldLayout);
check('stale text draft fails while prior active layout remains unchanged',draftValidate({...roleArgs25,expectedText:'stale'})===false&&globalThis.__pricoveryFields===oldLayout);
const photoLabel='body>main:nth-of-type(1)>div:nth-of-type(1)>div:nth-of-type(2)>div:nth-of-type(5)>img:nth-of-type(1)';selectors[photoLabel]=[b24cards[4].image];b24cards[4].image.getBoundingClientRect=()=>({left:0,top:100,right:400,bottom:700,width:400,height:600});
check('photo label validates actual observed image URL without requiring title or video',draftValidate({...roleArgs25,selector:photoLabel,role:'photo',expectedText:'',fields:{...fields,[photoLabel]:'photo'}}));
const adLabel='body>main:nth-of-type(1)>div:nth-of-type(1)>div:nth-of-type(2)>div:nth-of-type(5)';selectors[adLabel]=[b24cards[4].root];
check('ad label validates source exclusion without requiring video',draftValidate({...roleArgs25,selector:adLabel,role:'ad',expectedText:'',fields:{...fields,[adLabel]:'ad'}}));
call('loadLayout',{fields:{...fields,[adLabel]:'ad'}});const adCheck=view();check('ad capture evidence remains visible in diagnostic even when excluded from canonical feed',adCheck.roleAudit?.some(x=>x.role==='ad'&&x.observed));
console.log(count+' role and inspection checks passed including transactional role validation');
