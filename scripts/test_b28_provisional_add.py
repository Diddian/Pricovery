#!/usr/bin/env python3
"""Actual extracted admission and item-only handoff. UIKit/media player and stores stubbed."""
from pathlib import Path
import tempfile,subprocess,sys
s=Path(sys.argv[1]).read_text()
def extract(marker):
 a=s.index(marker); b=s.index('{',a); i=b+1; depth=1
 while depth:
  if s[i]=='{':depth+=1
  if s[i]=='}':depth-=1
  i+=1
 return s[a:i]
markers=['func canInstallReviewed(', 'func installReviewed(', 'static func matchesPreview(']
legacy='private struct PreparedReviewedInstallation' not in s
if not legacy: markers += ['private struct PreparedReviewedInstallation', 'private func prepareReviewedInstallation(', 'private func applyReviewedInstallation(']
trial='fileprivate func addTrial(' in s
if trial: markers += ['fileprivate func addTrial(']
methods='\n'.join(extract(n) for n in markers)
a=s.index('    func startBrowserFeed(_ request: BrowserFeed)')
b=s.index('        var cursorHandedOff',a)
branch=s[a:b]+'\n        sourceRuleWriteCount += 1 // Only if source-wide branch was reached.\n    }'
explore=extract('private var results: [PricoveryClip]') if 'private var results: [PricoveryClip]' in s else ''
fixture=r'''
import Foundation
struct PricoveryClip {
 var url:String; var title:String="";var thumbnail:String?=nil; var kind:String?=nil;var originalPage:String?=nil;var accountSource:String?=nil
 var tags:[String]?=nil;var width:Int?=nil;var height:Int?=nil;var portraitHint:Bool?=nil;var mediaEvidence:Bool?=nil;var taught:Bool?=nil
 var linkedVideo:Bool?=nil;var previewURLs:[String]?=nil;var live:Bool?=nil;var postLink:String?=nil;var creator:String?=nil;var caption:String?=nil;var evidencePath:String?=nil
 var gallery:[PricoveryClip]?=nil;var galleryID:String?=nil;var child:Int?=nil;var replayIdentity:String?=nil;var siteLabel:String?=nil;var cardEvidence:String?=nil;var labelledTitle:Bool?=nil;var labelledCaption:Bool?=nil
 var isImage=false;var deniedPlayback=false
 var id:String{galleryID ?? url};var stableKey:String{postLink ?? url}
 func allowsPlayback(_ url:URL)->Bool {!deniedPlayback}
 func matchesLoadedSearch(_ query:PricoveryLoadedSearch.Query)->Bool{query.terms.allSatisfy{title.lowercased().contains($0)}}
}
final class AVURLAsset {let url:URL;init(_ url:URL){self.url=url}}
struct Time {let seconds:Double; static let zero=Time(seconds:0)}
final class Item {
 enum Status {case readyToPlay,failed}
 var status:Status = .readyToPlay;var asset:Any;var preferredForwardBufferDuration=0.0;var preferredPeakBitRate=0.0;var duration=Time(seconds:10)
 init(_ url:URL){asset=AVURLAsset(url)}; func currentTime()->Time{.zero}
}
final class AVPlayer {
 enum Status {case ready,failed};var status:Status = .ready;var currentItem:Item?;var isMuted=true;var pauses=0
 init(_ url:URL){currentItem=Item(url)}
 func pause(){pauses+=1};func seek(to:Time){}
}
struct ReviewedFeed {
 var rows:[PricoveryClip]=[];var focus:PricoveryClip;var ignored:[PricoveryClip]=[];var actual:URL?=nil;var player:AVPlayer?=nil; var image:String?=nil;var replace=false
}
struct BrowserFeed {var profile:UUID;var reviewed:ReviewedFeed;var savedOwner:URL?;var page:URL;var itemOnly=true}
enum PlaybackPolicy{static let bufferSeconds=5.0}
enum PricoveryTeachingMetadata {static func matches(_ a:PricoveryClip,_ b:PricoveryClip,entry:URL)->Bool{a.stableKey==b.stableKey}}
enum PricoveryProfilePolicy {static func listingURL(_ url:URL)->URL? { url.scheme=="https" && url.user==nil ? url:nil }
 static func singleMediaEntry(_ url:URL)->Bool { ["mp4","png"].contains(url.pathExtension) || url.path.hasPrefix("/shorts/") }
 static func feedEntry(start:URL,current:URL)->URL? { ["mp4","png"].contains(current.pathExtension) ? nil : listingURL(current) }}
enum Diagnostics{static func note(_ text:String,_ count:Int=0){}}
final class Job{func cancel(){}}
final class Decoded {func add(_ item:Item){}}
enum Event{case queued,validated,playable}
final class Harness {
 let profileID=UUID();var exploreQuery="";var selected:String?;var clips:[PricoveryClip]=[];var pending:[PricoveryClip]=[];var pages:[PricoveryClip]{clips+pending}
 struct Source {var url:String;var listing:String;var isEnabled=true}
 struct Profile {var sources:[Source]=[]}
 var registry=[Source(url:"https://site.test/feed",listing:"https://site.test/feed")]
 var activeProfile:Profile { .init(sources:registry.map{var row=$0;row.isEnabled=row.isEnabled && enabled;return row}) }
 var registryWrites=0;var registryFailure=false;var continuations=0;var replaying=false
 func addSource(_ url:URL,useSession:Bool=false)->Bool{guard !registryFailure else{return false};registryWrites+=1;registry.append(.init(url:url.absoluteString,listing:url.absoluteString));return true}
 func continueAddedTrial(owner:URL,focusID:String,profile:UUID){if profile==profileID && pages.contains(where:{$0.id==focusID && $0.accountSource==owner.absoluteString}){continuations+=1}}
 func isPlayableInFeed(_ item:PricoveryClip)->Bool{ item.isImage ? images[item.id] != nil : players[item.id]?.currentItem?.status == .readyToPlay }
 var sourceRuleWriteCount=0;var sourceRuleRevision="old";var message="";var enabled=true;var skipLive=false;var hideImages=false
 var players:[String:AVPlayer]=[:];var images:[String:String]=[:];var pinned:[String:URL]=[:];var playbackRoutes:[String:String]=[:]
 var captureJobs:[String:Job]=[:];var temporaryVideos:[String:URL]=[:];var firstFrames:[String:String]=[:]
 var validatedIDs=Set<String>();var queuedRefillAttempt:[String:UUID]=[:];var frameOrder:[String]=[]
 var seenIDs=Set<String>();var stableIDs=Set<String>();var observed=Set<String>();var rejected=Set<String>();var resumePaused:String?;var playbackQuality="default";var mute=true;let decodedItems=Decoded()
 var blocks=0;var stops=0;var reports=0
 static func webURL(_ s:String)->URL?{URL(string:s)}
 func enabledSource(_ origin:String)->Bool{enabled}
 func isExcluded(_ clip:PricoveryClip)->Bool{false}
 func excluded(_ url:URL)->Bool{false}
 func imagesHidden(for owner:URL)->Bool{hideImages}
 func entryURL(_ owner:URL)->URL{owner}
 func applyingSavedPostText(to item:PricoveryClip,owner:URL)->PricoveryClip{item}
 func stop(){stops+=1}
 func jump(_ id:String){selected=id}
 func block(_ clip:PricoveryClip,domain:Bool){blocks+=1}
 func releaseTeachingReservations(_ clips:[PricoveryClip]){}
 func report(_ owner:URL,_ event:Event){reports+=1}
 func reportClip(_ clip:PricoveryClip,_ event:Event){reports+=1}
 func warmItem(_ clip:PricoveryClip){}
 func admitValidated(_ item:PricoveryClip){clips.append(item);validatedIDs.insert(item.id)}
 METHODS
 BRANCH
}
enum PricoveryLoadedSearch{struct Query{let terms:[String];init(_ value:String){terms=value.lowercased().split(separator:" ").map(String.init)}}}
struct PricoveryExplorePosition{var owner:UUID;var query:String;var orderedIDs:[String]}
struct ExploreProbe {
 let model:Harness
 var position:PricoveryExplorePosition?=nil
 EXPLORER
 func visible()->[PricoveryClip]{results}
}
func observe(_ name:String,_ block:()->Bool){let ok=block();print(ok ? "PASS" : "FAIL",name);precondition(ok,name)}
let owner=URL(string:"https://site.test/feed")!,other=URL(string:"https://other.test/feed")!,asset=URL(string:"https://site.test/a.mp4")!
func video(_ url:URL=asset,owner:String?=owner.absoluteString,title:String="")->ReviewedFeed {
 .init(focus:.init(url:url.absoluteString,title:title,accountSource:owner),actual:url,player:AVPlayer(url))
}
func request(_ model:Harness,_ batch:ReviewedFeed,profile:UUID?=nil)->BrowserFeed{.init(profile:profile ?? model.profileID,reviewed:batch,savedOwner:owner,page:owner)}
observe("untitled playable trial with no lesson receipt enters actual canonical pages, selected and ready"){
 let m=Harness();let b=video()
 m.startBrowserFeed(request(m,b))
 return m.pages.count==1 && m.pages.first?.title=="" && m.pages.first?.accountSource==owner.absoluteString &&
 m.selected==b.focus.id && m.players[b.focus.id]===b.player && (LEGACY || m.validatedIDs.contains(b.focus.id)) && m.sourceRuleWriteCount==0 && m.sourceRuleRevision=="old"
}
observe("canonical trial item visible in unfiltered Explore immediately; search preserves filter"){
 let m=Harness();let b=video()
 m.startBrowserFeed(request(m,b))
 guard ExploreProbe(model:m).visible().first?.id==b.focus.id else{return false}
 m.exploreQuery="other"
 return ExploreProbe(model:m).visible().isEmpty && m.pages.first?.id==b.focus.id
}
observe("decoded untitled image without separate thumbnail enters canonical feed"){
 let m=Harness();let b=ReviewedFeed(focus:.init(url:"https://site.test/photo.png",accountSource:owner.absoluteString,isImage:true),image:"decoded")
 m.startBrowserFeed(request(m,b))
 return m.pages.count==1 && m.images[b.focus.id]=="decoded" && m.selected==b.focus.id && m.sourceRuleWriteCount==0
}
observe("failed video preview cannot be treated as playable"){
 let m=Harness();let b=video();b.player?.currentItem?.status = .failed
 m.startBrowserFeed(request(m,b))
 return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
observe("resolved URL not matching actual player asset cannot enter Tapes"){
 let m=Harness();var b=video();b.actual=URL(string:"https://site.test/different.mp4")
 m.startBrowserFeed(request(m,b))
 return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
observe("foreign profile cannot publish media")
{
 let m=Harness();m.startBrowserFeed(request(m,video(),profile:UUID()))
 return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
observe("disabled source rejected before explicit enable")
{
 let m=Harness();m.enabled=false;m.startBrowserFeed(request(m,video()))
 return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
observe("source provenance explicitly foreign should not be silently relabelled [adverse]")
{
 let m=Harness();let b=video(owner:other.absoluteString);m.startBrowserFeed(request(m,b))
 return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
observe("same asset already owned by other source is not overwritten")
{
 let m=Harness();m.clips=[.init(url:asset.absoluteString,accountSource:other.absoluteString)]
 m.startBrowserFeed(request(m,video()))
 return m.pages.count==1 && m.pages.first?.accountSource==other.absoluteString && m.sourceRuleWriteCount==0
}
observe("adding exact same source item twice is idempotent and preserves other sources")
{
 let m=Harness();m.clips=[.init(url:"https://other.test/b.mp4",accountSource:other.absoluteString)]
 let b=video();m.startBrowserFeed(request(m,b));m.startBrowserFeed(request(m,b))
 return m.pages.count==2 && m.pages.filter{$0.accountSource==owner.absoluteString}.count==1 &&
 m.pages.filter{$0.accountSource==other.absoluteString}.count==1 && m.sourceRuleWriteCount==0
}
observe("malformed insecure media address refused")
{
 let m=Harness();let b=video(URL(string:"http://example.test/a.mp4")!)
 m.startBrowserFeed(request(m,b));return m.pages.isEmpty && m.sourceRuleWriteCount==0
}
if TRIAL {
 observe("new source registered once only after exact playable preflight; no rule learned"){
  let m=Harness();m.registry=[]
  m.startBrowserFeed(request(m,video()))
  guard m.pages.count==1 && m.registryWrites==1 && m.continuations==1 else{return false}
  m.startBrowserFeed(request(m,video()))
  return m.registryWrites==1 && m.pages.count==1 && m.continuations==2 && m.sourceRuleWriteCount==0
 }
 observe("standalone direct video accepts the decoded asset without making a source"){
  let m=Harness();m.registry=[]
  let b=video(owner:asset.absoluteString)
  let r=BrowserFeed(profile:m.profileID,reviewed:b,savedOwner:asset,page:asset)
  m.startBrowserFeed(r)
  return m.pages.count==1 && m.pages[0].url==asset.absoluteString && m.registryWrites==0 && m.continuations==0
 }
 observe("standalone decoded photo has no lesson or registry write"){
  let m=Harness();m.registry=[]
  let raw=URL(string:"https://site.test/photo.png")!
  let b=ReviewedFeed(focus:.init(url:raw.absoluteString,accountSource:raw.absoluteString,isImage:true),image:"decoded")
  m.startBrowserFeed(.init(profile:m.profileID,reviewed:b,savedOwner:raw,page:raw))
  return m.pages.count==1 && m.images[b.focus.id]=="decoded" && m.registryWrites==0 && m.sourceRuleWriteCount==0
 }
 observe("exact Shorts trial preserves the post and binds the verified stream without a source write"){
  let m=Harness();m.registry=[]
  let post=URL(string:"https://site.test/shorts/LabShort001")!
  var b=video(owner:post.absoluteString)
  b.focus.url=post.absoluteString;b.focus.postLink=post.absoluteString;b.focus.kind=nil;b.focus.linkedVideo=true
  m.startBrowserFeed(.init(profile:m.profileID,reviewed:b,savedOwner:post,page:post))
  return m.pages.count==1 && m.pages[0].postLink==post.absoluteString &&
    m.pinned[post.absoluteString]==asset && m.registryWrites==0
 }
 observe("new source failed persistence leaves feed and source registry unchanged"){
  let m=Harness();m.registry=[];m.registryFailure=true
  m.startBrowserFeed(request(m,video()))
  return m.pages.isEmpty && m.registry.isEmpty && m.registryWrites==0 && m.continuations==0
 }
 observe("failed preview for unknown source never mutates registry"){
  let m=Harness();m.registry=[];let b=video();b.player?.currentItem?.status = .failed
  m.startBrowserFeed(request(m,b))
  return m.pages.isEmpty && m.registry.isEmpty && m.registryWrites==0
 }
 observe("Add ignores teach-only replace and excluded rows, preserves other same-source media"){
  let m=Harness();let prior=PricoveryClip(url:"https://site.test/prior.mp4",accountSource:owner.absoluteString)
  m.clips=[prior];var b=video();b.replace=true;b.ignored=[prior];b.rows=[prior]
  m.startBrowserFeed(request(m,b))
  return m.pages.count==2 && m.pages.contains(where:{$0.id==prior.id}) && m.blocks==0 && m.sourceRuleWriteCount==0
 }
 observe("rotating listing URL becomes exact verified asset, not post identity"){
  let m=Harness();var b=video();b.focus.url=owner.absoluteString;b.focus.postLink=owner.absoluteString
  m.startBrowserFeed(request(m,b))
  return m.pages.first?.url==asset.absoluteString && m.pages.first?.postLink==nil && m.pages.first?.taught==false
 }
 observe("listing alias resolves existing source, no duplicate registry or relabelled foreign origin"){
  let m=Harness();m.registry=[.init(url:"https://site.test/origin",listing:owner.absoluteString)]
  let b=video(owner:owner.absoluteString);m.startBrowserFeed(request(m,b))
  return m.pages.first?.accountSource=="https://site.test/origin" && m.registryWrites==0 && m.sourceRuleWriteCount==0
 }
 observe("ambiguous listing refuses to select one source arbitrarily"){
  let m=Harness();m.registry=[.init(url:"https://site.test/a",listing:owner.absoluteString),.init(url:"https://site.test/b",listing:owner.absoluteString)]
  m.startBrowserFeed(request(m,video()))
  return m.pages.isEmpty && m.registryWrites==0
 }
}
observe("control: explicit source-rule branch distinct from item trial")
{
 let m=Harness();var r=request(m,video());r.itemOnly=false;m.startBrowserFeed(r)
 return m.pages.isEmpty && m.sourceRuleWriteCount==1
}
'''
fixture=fixture.replace('TRIAL','true' if trial else 'false').replace('EXPLORER',explore).replace('LEGACY','true' if legacy else 'false').replace('METHODS',methods).replace('BRANCH',branch)
with tempfile.TemporaryDirectory(dir=str(Path(__file__).parent)) as d:
 p=Path(d)/'probe.swift';p.write_text(fixture)
 subprocess.run(['swiftc','-module-cache-path',str(Path(d)/'cache'),str(p),'-o',str(Path(d)/'probe')],check=True)
 subprocess.run([str(Path(d)/'probe')],check=True)
