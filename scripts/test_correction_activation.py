"""Run actual B24 correction policy with synthetic local identities; no media/network."""
from pathlib import Path
import os,subprocess,tempfile,sys
source=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
plan=source[source.index('private enum FeedDirection:'):source.index('private struct FeedPosition:')]
pair=source[source.index('@MainActor\nprivate enum FeedPairPolicy'):source.index('private struct SnapshotVideo:')].replace('@MainActor\n','')
manual=source[source.index('private extension FeedContinuation {\n    @MainActor mutating func recordManualPairs'):source.index('private enum ReviewedFeedPurpose:')].replace('@MainActor ','')
batch=source[source.index('    func correctSnapshotPairs('):source.index('    fileprivate func isTeachingExcluded')]
header=r'''
import Foundation
#if canImport(CryptoKit)
import CryptoKit
#endif
private enum PricoveryBookmarks {
 static func fingerprint(_ value:String)->String {
 #if canImport(CryptoKit)
 return Data(SHA256.hash(data:Data(value.utf8))).base64EncodedString()
 #else
 // Only portable test adapter; production retains SHA256 fingerprint.
 var a:UInt64=14695981039346656037
 for b in value.utf8 {a=(a ^ UInt64(b)) &* 1099511628211}
 var data=Data();for i in 0..<4{var v=(a &+ UInt64(i)) .littleEndian; data.append(Data(bytes:&v,count:8))}
 return data.base64EncodedString()
 #endif
 }
}
private struct PricoveryClip: Equatable { let url:String; var title="";var caption:String?=nil;var labelledTitle:Bool?=nil;var labelledCaption:Bool?=nil; var postLink:String?=nil; var accountSource:String?=nil; var thumbnail:String?=nil; var isImage=false; var gallery:[PricoveryClip]?=nil; var cardEvidence:FeedCardEvidence?=nil; var linkedVideo:Bool?=nil
 var galleryID:String?, replayIdentity:String?, siteLabel:String?, previewURLs:[String]?, evidencePath:String?
 var child:Int?
 var id:String { galleryID ?? url }
 var stableKey:String { postLink ?? url }
 func allowsPlayback(_ u:URL)->Bool { true } }
private struct SnapshotPair { let poster:PricoveryClip; let video:PricoveryClip; let actual:URL; let post:URL?; let group:String?; var verifiedPlayer:Player?=nil }
private enum PricoveryProfilePolicy {
 static func playlist(_ u:URL)->Bool { false }
 static func youtubeID(_ s:String)->String? { nil }
 static func isYouTube(_ u:URL)->Bool { false }
 static func listingURL(_ u:URL)->URL? { u }
}
'''
batch_stubs=r'''
private final class Player { func pause() {} }
private struct SnapshotVideo { let clip:PricoveryClip; let actual:URL? }
private struct PairSnapshot {
 let profile:UUID; let feedGeneration:UUID; let correctionID:String?; let entry:URL
 let seed:PricoveryClip?; var sourceEpoch:UUID?=nil
 func contains(_ poster:PricoveryClip,_ video:SnapshotVideo) -> Bool { poster.isImage && !video.clip.isImage }
}
private enum SitePrivacy {
 struct Rules { var continuation:FeedContinuation? }
 static var saved=Rules()
 static var failWrite=false
 static var writes=0
 static func rules(_ url:URL,_ profile:UUID) -> Rules { saved }
 static func writeLesson<T>(_ pages:[URL],profile:UUID,_ commit:() -> T?) -> T? { failWrite ? nil : commit() }
 static func save(_ rules:Rules,_ entry:URL,_ profile:UUID) -> Bool { saved=rules; writes+=1; return true }
}
private final class Cursor { var taughtReplay=false }
private final class Library { func markCorrectedAssetStale(_ clip:PricoveryClip,profile:UUID) {} }
private final class Fixture {
 let profileID=UUID(), generation=UUID()
 var message="",selected:String?,clips=[PricoveryClip](),pending=[PricoveryClip]()
 var players=[String:Player](),images=[String:String](),cursors=[URL:Cursor]()
 var stableIDs=Set<String>(),seenIDs=Set<String>(), library:Library?=nil
 func sourceMutationIsCurrent(_ owner:URL,epoch:UUID?) -> Bool { epoch == nil }
 func excluded(_ url:URL) -> Bool { false }
 func entryURL(_ owner:URL) -> URL { owner }
 func applyingSavedPostText(to item:PricoveryClip,owner:URL) -> PricoveryClip { item }
 func replaceMedia(at index:Int,with replacement:PricoveryClip,verifiedURL:URL,verifiedPlayer:Player?) { clips[index]=replacement }
 func reconcileCorrection(_ owner:URL,plan:FeedContinuation,skipping:Set<String>) {}
''' + batch + "\n}\n"
tests=r'''
@main struct Check {
 static func main() throws {
  let owner=URL(string:"https://fixture.test/feed")!
  func cover(_ i:Int, shape:String="article|img>a|attribute") -> PricoveryClip { .init(url:"https://cdn.test/cover\(i).jpg",postLink:"https://fixture.test/watch?v=\(i)",accountSource:owner.absoluteString,isImage:true,cardEvidence:.init(shape:shape,role:.thumbnail,stream:"https://cdn.test/\(i).mp4")) }
  func pair(_ i:Int, videoRoute:String?=nil) -> SnapshotPair {
    let p=cover(i), post=URL(string:p.postLink!)!, target=videoRoute ?? p.postLink!
    let v=PricoveryClip(url:"https://cdn.test/\(i).mp4",postLink:target,accountSource:owner.absoluteString,linkedVideo:true)
    return .init(poster:p,video:v,actual:URL(string:v.url)!,post:post,group:FeedContinuation.cardGroup(post))
  }
  var plan=FeedContinuation()
  plan.recordManualPairs([pair(1)],entry:owner)
  precondition(plan.suppressedPoster(cover(1)) && plan.observedPair(cover(2)) == nil && plan.thumbnailGroup == nil)
  precondition(plan.pendingThumbnailGroups?.first?.subjects.count == 1 && plan.pendingCardRules?.first?.subjects.count == 1)
  print("PASS one exact pair immediate, reusable rule staged")
  plan.recordManualPairs([pair(1)],entry:owner)
  precondition(plan.thumbnailGroup == nil && plan.observedPair(cover(2)) == nil)
  print("PASS repeat same post does not promote")
  let roundTrip=try JSONDecoder().decode(FeedContinuation.self,from:JSONEncoder().encode(plan))
  precondition(roundTrip == plan && roundTrip.safe && roundTrip.hasPrivateMediaEvidence)
  plan=roundTrip; plan.recordManualPairs([pair(2)],entry:owner)
  precondition(plan.explicitThumbnailPair == true && plan.observedPair(cover(3))?.absoluteString == cover(3).cardEvidence?.stream)
  print("PASS second distinct verified post promotes and fresh resource is observed")
  precondition(plan.hidePhoto(cover(3)) && plan.suppressedPoster(cover(3)) && !plan.suppressedPoster(cover(4)))
  precondition(plan.observedPair(cover(4)) != nil)
  print("PASS contrary single exact hide preserves established pair rule")
  precondition(plan.hidePhoto(cover(4)) && plan.suppressedPoster(cover(5)))
  print("PASS distinct second hide promotes new reusable rule")
  var old=FeedContinuation();let one=URL(string:"https://fixture.test/watch?v=1")!,two=URL(string:"https://fixture.test/watch?v=2")!
  precondition(!old.recordVerifiedThumbnailGroup(post:one,group:FeedContinuation.cardGroup(one)!))
  precondition(!old.recordVerifiedThumbnailGroup(post:one,group:FeedContinuation.cardGroup(one)!))
  precondition(old.recordVerifiedThumbnailGroup(post:two,group:FeedContinuation.cardGroup(two)!))
  let previous=old.thumbnailGroup
  let different=URL(string:"https://fixture.test/video/42")!
  precondition(!old.recordVerifiedThumbnailGroup(post:different,group:FeedContinuation.cardGroup(different)!))
  precondition(old.thumbnailGroup==previous)
  print("PASS new one-observation route does not overwrite previous verified group")
  let mismatch=pair(1,videoRoute:"https://fixture.test/video/1")
  precondition(FeedPairPolicy.match(poster:mismatch.poster,video:mismatch.video,actual:mismatch.actual,entry:owner)==nil)
  var exact=FeedContinuation();exact.recordManualPairs([mismatch],entry:owner)
  precondition(exact.suppressedPoster(mismatch.poster) && exact.thumbnailGroup==nil)
  print("PASS same numeric ID in different generic routes cannot auto-pair; exact manual pair retained")
  let model=Fixture()
  model.selected=cover(1).id
  model.clips=[cover(1),pair(1).video,cover(2),pair(2).video]
  let snapshot=PairSnapshot(profile:model.profileID,feedGeneration:model.generation,
                            correctionID:cover(1).id,entry:owner,seed:cover(1))
  let original=model.clips
  var foreign=pair(2).video
  foreign.accountSource="https://another.test/feed"
  let wrong=SnapshotPair(poster:cover(2),video:foreign,actual:pair(2).actual,post:pair(2).post,group:pair(2).group)
  precondition(!model.correctSnapshotPairs(snapshot,[pair(1),wrong]))
  precondition(model.clips==original && SitePrivacy.writes==0)
  SitePrivacy.failWrite=true
  precondition(!model.correctSnapshotPairs(snapshot,[pair(1),pair(2)]))
  precondition(model.clips==original && SitePrivacy.writes==0)
  SitePrivacy.failWrite=false
  precondition(model.correctSnapshotPairs(snapshot,[pair(1),pair(2)]))
  precondition(SitePrivacy.writes==1 && model.clips.map(\.id)==[cover(1).id,cover(2).id])
  precondition(model.clips.allSatisfy { !$0.isImage } && model.selected==cover(1).id)
  precondition(SitePrivacy.saved.continuation?.suppressedPoster(cover(1))==true)
  precondition(SitePrivacy.saved.continuation?.suppressedPoster(cover(2))==true)
  print("PASS actual two-pair correction validates the batch, preserves slots, and rolls back on save or owner failure")
  plan.clearPrivateMediaEvidence();precondition(!plan.hasPrivateMediaEvidence)
  print("PASS staged private evidence clears with exact evidence")
 }
}
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'check.swift';p.write_text(header+plan+pair+manual+batch_stubs+tests)
 swift=os.environ.get('SWIFTC','swiftc');cmd=[swift,'-module-cache-path',str(Path(d)/'cache'),'-parse-as-library',str(p),'-o',str(Path(d)/'check')]
 subprocess.run(cmd,check=True);subprocess.run([str(Path(d)/'check')],check=True)
