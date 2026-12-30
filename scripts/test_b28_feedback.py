#!/usr/bin/env python3
"""Exercise actual Pricovery B27/B28 production feedback/select receipt functions.
Dependencies (store/network/player) are stubbed. Not a native UI or persistence test."""
from pathlib import Path
import tempfile, subprocess, sys
source=Path(sys.argv[1])
s=source.read_text()
def extract(marker):
 a=s.index(marker); b=s.index('{',a); i=b+1; depth=1
 while depth:
  if s[i]=='{':depth+=1
  if s[i]=='}':depth-=1
  i+=1
 return s[a:i]
def scope(mark):
 return extract(mark)
methods='\n'.join(extract(n) for n in ('private static func removeContribution(', 'fileprivate func reconcileLikedFeedback(', 'func feedback(_ clip:', 'fileprivate func tapeSelection(', 'fileprivate func ownsTapeSelection('))
if 'private func applyReaction(' in s: methods += '\n'+extract('private func applyReaction(')
selection=extract('private struct PricoveryTapeSelection')
apply=extract('static func applyFeedback(_ weights:')
src=r'''
import Foundation
struct PricoveryClip {var id:String;var stableKey:String;var url:String;var interestTags:[String]=[];var accountSource:String?=nil;var child:Int?=nil}
struct PricoveryProfile {
 struct Feedback {let value:Int;let contribution:[String:Int];let exclusion:String?}
 let id:UUID; var feedback:[String:Feedback]?=nil; var learnedTags:[String:Int]=[:]
}
enum PricoveryProfilePolicy {static func normalizeTag(_ s:String)->String{s.lowercased()}; APPLY}
final class PricoveryBookmarks {
 struct Entry {let owner:UUID;let postKey:String;let legacyPostIdentity:String?;var interestTags:[String]?=nil}
 var owner:UUID; var liked=Set<String>(); var writes=0; var fail=false
 static func postIdentity(_ clip:PricoveryClip)->String{clip.stableKey}
 func containsSavedLike(_ entry:Entry)->Bool{entry.owner==owner && liked.contains(entry.postKey)}
 func hasLegacyLike(_ clip:PricoveryClip,entry:Entry?,profile:UUID)->Bool{false}
 func setSavedLike(_ entry:Entry,liked value:Bool)->Bool{
  guard entry.owner==owner,!fail else{return false};writes+=1
  if value{liked.insert(entry.postKey)}else{liked.remove(entry.postKey)}
  return true
 }
 init(_ id:UUID){owner=id}
 static func fingerprint(_ s:String)->String{s}
 func currentLikeKeys(_ id:UUID)->Set<String>?{owner == id ? liked : nil}
 func isLiked(_ clip:PricoveryClip,profile:UUID)->Bool{profile==owner && liked.contains(clip.stableKey)}
 func setLike(_ clip:PricoveryClip,profile:UUID,actual:URL?,liked value:Bool)->Bool{
  guard owner==profile,!fail else{return false};writes+=1
  if value{liked.insert(clip.stableKey)}else{liked.remove(clip.stableKey)}
  return true
 }
}
SELECTION
final class Harness {
 var profileID=UUID(); var replaying=false; var reactionOwner:Harness?; var savedEntry:PricoveryBookmarks.Entry?
 func contextualEntry(_ clip:PricoveryClip)->PricoveryBookmarks.Entry?{savedEntry}
 var generation=UUID(); var selectionRevision:UInt64=0
 var selected:String? { didSet { if selected != oldValue { selectionRevision &+= 1 } } }
 var clips:[PricoveryClip]=[];var pages:[PricoveryClip]{clips}
 lazy var library:PricoveryBookmarks?=PricoveryBookmarks(profileID)
 lazy var profiles:[PricoveryProfile]=[.init(id:profileID)]
 var message=""; var reactions:[String:Int]=[:];var persistenceFailed=false; var writes=0;var related=0;var posters=0;var ranking=0
 var persisted:[PricoveryProfile]=[]
 struct Exclusion{let id:String}
 func itemExclusion(_ clip:PricoveryClip)->Exclusion?{.init(id:clip.stableKey)}
 func persistProfiles(_ updated:[PricoveryProfile])->Bool{if persistenceFailed{return false};writes+=1;persisted=updated;return true}
 func downloadURL(_ clip:PricoveryClip)->URL?{URL(string:clip.url)}
 func cachePoster(_ clip:PricoveryClip){posters+=1}
 func fetchLikedRelated(_ clip:PricoveryClip){related+=1}
 func rankPending(){ranking+=1}
 METHODS
}
func observe(_ name:String,_ block:()->Bool){let ok=block();print(ok ? "PASS" : "FAIL",name);precondition(ok,name)}
func fixture()->(Harness,PricoveryClip,PricoveryClip){
 let m=Harness()
 let a=PricoveryClip(id:"a",stableKey:"a",url:"https://site.test/a",interestTags:["design"])
 let b=PricoveryClip(id:"b",stableKey:"b",url:"https://site.test/b",interestTags:["music"])
 m.clips=[a,b];m.selected=a.id
 return(m,a,b)
}
observe("one local like commits one store/rank operation and one related-fetch"){
 let(m,a,_)=fixture()
 return m.feedback(a,delta:3,toggle:false) && m.library!.liked==["a"] && m.profiles[0].learnedTags==["design":3] && m.related==1 && m.writes==1 && m.library!.writes==1
}
observe("repeat double tap idempotent and no duplicated save/fetch"){
 let(m,a,_)=fixture()
 _=m.feedback(a,delta:3,toggle:false); let second=m.feedback(a,delta:3,toggle:false)
 return !second && m.related==1 && m.writes==1 && m.library!.writes==1 && m.profiles[0].learnedTags==["design":3]
}
observe("explicit unlike returns exact prior rank"){
 let(m,a,_)=fixture();m.profiles[0].learnedTags=["design":19]
 _=m.feedback(a,delta:3,toggle:false)
 guard m.profiles[0].learnedTags["design"]==20 else{return false}
 return m.feedback(a,delta:3,toggle:true) && m.profiles[0].learnedTags==["design":19] && m.library!.liked.isEmpty && m.related==1
}
observe("different selected post rejects delayed like without mutation"){
 let(m,a,b)=fixture();m.selected=b.id
 return !m.feedback(a,delta:3) && m.writes==0 && m.library!.liked.isEmpty
}
observe("foreign profile store rejects action"){
 let(m,a,_)=fixture();m.library!.owner=UUID()
 return !m.feedback(a,delta:3) && m.writes==0 && m.related==0
}
observe("profile persistence failure never adds local like"){
 let(m,a,_)=fixture();m.persistenceFailed=true
 return !m.feedback(a,delta:3) && m.library!.liked.isEmpty && m.profiles[0].learnedTags.isEmpty && m.related==0 && m.message.contains("Could not")
}
observe("store failure rolls back committed rank and returns failure"){
 let(m,a,_)=fixture();m.library!.fail=true
 return !m.feedback(a,delta:3) && m.library!.liked.isEmpty && m.persisted[0].learnedTags.isEmpty && m.profiles[0].learnedTags.isEmpty && m.related==0 && m.writes==2
}
observe("post-level negative then positive replaces previous contribution"){
 let(m,a,_)=fixture(); _=m.feedback(a,delta:-3)
 return m.feedback(a,delta:3,toggle:false) && m.profiles[0].learnedTags==["design":3] && m.library!.liked==["a"]
}
observe("Library unlike later reconciliation removes positive receipt only"){
 let(m,a,b)=fixture();_=m.feedback(a,delta:3,toggle:false);m.selected=b.id;_=m.feedback(b,delta:3,toggle:false)
 m.library!.liked.remove("a");m.reconcileLikedFeedback()
 return m.profiles[0].learnedTags==["music":3] && m.profiles[0].feedback?.keys.sorted()==["b"]
}
observe("Library re-like must restore ranking rather than just store entry [adverse B27]"){
 let(m,a,_)=fixture();_=m.feedback(a,delta:3,toggle:false)
 m.library!.liked.remove("a");m.reconcileLikedFeedback()
 if B28 {
  let context=Harness();context.profileID=m.profileID;context.clips=[a];context.selected=a.id;context.replaying=true;context.reactionOwner=m
  context.savedEntry = .init(owner:m.profileID,postKey:"a",legacyPostIdentity:nil)
  _=context.feedback(a,delta:3,toggle:false)
 } else { m.library!.liked.insert("a");m.reconcileLikedFeedback() }
 return m.profiles[0].learnedTags["design"]==3
}
if B28 {
 observe("contextual unlike/re-like uses canonical owner ledger but not website fetch"){
  let(m,a,_)=fixture();_=m.feedback(a,delta:3,toggle:false)
  let context=Harness();context.profileID=m.profileID;context.clips=[a];context.selected=a.id;context.replaying=true;context.reactionOwner=m
  context.savedEntry = .init(owner:m.profileID,postKey:"a",legacyPostIdentity:nil)
  guard context.feedback(a,delta:3,toggle:true),m.library!.liked.isEmpty,m.profiles[0].learnedTags.isEmpty else {return false}
  return context.feedback(a,delta:3,toggle:false) && m.library!.liked==["a"] && m.profiles[0].learnedTags==["design":3] && m.related==1
 }
 observe("contextual re-like without saved/canonical tags should preserve exact known contribution [adverse B28]"){
  let(m,a,_)=fixture();_=m.feedback(a,delta:3,toggle:false)
  var replay=a; replay.interestTags=[]
  let context=Harness();context.profileID=m.profileID;context.clips=[replay];context.selected=replay.id;context.replaying=true;context.reactionOwner=m
  context.savedEntry = .init(owner:m.profileID,postKey:"a",legacyPostIdentity:nil)
  guard context.feedback(replay,delta:3,toggle:true),m.library!.liked.isEmpty else {return false}
  return context.feedback(replay,delta:3,toggle:false) && m.library!.liked==["a"] && m.profiles[0].learnedTags==["design":3]
 }
 observe("contextual wrong owner refuses reaction even if selected and saved ID match"){
  let(m,a,_)=fixture();let context=Harness();context.clips=[a];context.selected=a.id;context.replaying=true;context.reactionOwner=m
  context.savedEntry = .init(owner:context.profileID,postKey:"a",legacyPostIdentity:nil)
  return !context.feedback(a,delta:3,toggle:false) && m.library!.liked.isEmpty && m.writes==0
 }
}
observe("stale action token rejected after swipe away and back to same post"){
 let(m,a,b)=fixture();let t=m.tapeSelection(a)
 guard m.ownsTapeSelection(t) else{return false}
 m.selected=b.id;m.selected=a.id
 return !m.ownsTapeSelection(t)
}
observe("gallery child resource changes without changing post ID invalidate receipt"){
 let(m,a,_)=fixture();let t=m.tapeSelection(a)
 m.clips[0].url="https://site.test/child2"
 return !m.ownsTapeSelection(t)
}
observe("generation changes invalidate receipt even if same item resurfaces"){
 let(m,a,_)=fixture();let t=m.tapeSelection(a)
 m.generation=UUID()
 return !m.ownsTapeSelection(t)
}
'''
# tape-selection type is private in production; the extracted test harness is fileprivate-only scoped too
src=src.replace('B28', 'true' if 'private func applyReaction(' in s else 'false').replace('APPLY',apply).replace('SELECTION',selection).replace('METHODS',methods)
tool='swiftc'
with tempfile.TemporaryDirectory(dir=str(Path(__file__).parent)) as d:
 p=Path(d)/'probe.swift'; p.write_text(src)
 subprocess.run([tool,'-module-cache-path',str(Path(d)/'cache'),str(p),'-o',str(Path(d)/'probe')],check=True)
 subprocess.run([str(Path(d)/'probe')],check=True)
