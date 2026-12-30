"""Run exact collection/store operations against disposable Foundation files.
Linux adaptations: Combine property wrapper, filesystem root, resource backup/file protection, SHA fixture, poster actor counters.
"""
from pathlib import Path
import sys,tempfile,subprocess
p=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'Palladium/Views/ContentView.swift'
s=p.read_text(); body=s.split('final class PricoveryBookmarks:',1)[1].split('@MainActor\nstruct PricoveryBookmarkList:',1)[0]
body=body.replace('Data(SHA256.hash(data:Data(text.utf8))).base64EncodedString()','Data(text.utf8).base64EncodedString()').replace('URL.applicationSupportDirectory','fixtureRoot').replace('            try directory.setResourceValues(values)','            // iOS-only backup exclusion').replace('.completeFileProtection',' .atomic')
# adapt only native dependencies; actual mutation and disk commit/readback unchanged.
clip=s[s.index('    var stableKey: String {'):s.index('    func allowsPlayback(')]
pre='''import Foundation
@propertyWrapper struct Published<Value>{var wrappedValue:Value}
protocol ObservableObject {}
struct PricoveryProfile {let id:UUID}
struct Diagnostics {static func note(_ s:String){}}
struct PricoveryProfilePolicy {static func youtubeID(_ s:String)->String?{nil};static func topicText(_ s:String)->String{s}}
struct PricoveryDisplayMetadata {static func nonblank(_ s:String?)->String?{s};static func label(_ value:String?,addresses:[String?])->String{value ?? addresses.compactMap{$0}.compactMap{URL(string:$0)?.host}.first ?? "Website"}}
struct PricoveryFeedModel {static func webURL(_ s:String)->URL?{URL(string:s)}}
struct PricoveryClip {let url:String; var title:String;var thumbnail:String?;var kind:String?=nil;var accountSource:String?=nil;var originalPage:String?=nil;var postLink:String?=nil;var galleryID:String?=nil;var child:Int?=nil;var gallery:[PricoveryClip]?=nil;var siteLabel:String?=nil;var linkedVideo:Bool?=nil;var labelledTitle:Bool?=nil;var labelledCaption:Bool?=nil;var caption:String?=nil;var interestTags:[String]=[];var id:String{galleryID ?? url};var isImage:Bool{kind=="image"}}
extension Array {mutating func move(fromOffsets:IndexSet,toOffset:Int){}}
actor PricoveryPosterDisk {static let shared=PricoveryPosterDisk();var clears=0;var removes=0;func clear(_ owner:UUID,preserving:[String:[Int]]=[] as! [String:[Int]])->Bool {clears += 1; return true};func remove(_ owner:UUID,id:String,child:Int?)->Bool{removes+=1;return true}}
'''
# fix default dictionary literal
pre=pre.replace('=[] as! [String:[Int]]',' = [:]')
pre+='extension PricoveryClip {\n'+clip+'}\n'
new='static func postIdentity(' in body
checks='''
@MainActor func exercise() async throws {
 let owner=UUID(),other=UUID(), store=PricoveryBookmarks();store.sync([.init(id:owner),.init(id:other)],current:owner)
 let post="https://site.test/post/42",source="https://site.test/feed?a=1"
 let a=PricoveryClip(url:"https://cdn.test/a.jpg",title:"A",thumbnail:nil,kind:"image",accountSource:source,postLink:post,child:0)
 let b=PricoveryClip(url:"https://cdn.test/b.jpg",title:"B",thumbnail:nil,kind:"image",accountSource:source,postLink:post,child:1)
 precondition(store.add(a,profile:owner,actual:nil));precondition(store.add(b,profile:owner,actual:nil))
 let original=store.items.first{$0.child==0}!
 var updated=a;updated.title="Verified title";updated.labelledTitle=true;updated.caption="Verified description";updated.labelledCaption=true
 store.markViewed(a,profile:owner,actual:nil);precondition(store.setLike(a,profile:owner,actual:nil,liked:true));let list=store.createList("mine")!;var custom=PricoveryBookmarks.Entry(id:original.id,owner:original.owner,title:"My custom name",target:original.target,kind:original.kind,sourceKey:original.sourceKey,linked:original.linked,saved:original.saved,post:original.post,child:original.child,postIdentity:original.postIdentity,assetIdentity:original.assetIdentity,learnedTitle:"A")
 store.place(custom,in:list)
 let changed=store.projectVerifiedMetadata(from:a,to:updated,profile:owner)
 precondition(changed.contains("4 saved records"))
 let first=store.items.first{$0.child==0}!,second=store.items.first{$0.child==1}!
 precondition(first.title=="Verified title" && first.caption=="Verified description" && first.target==original.target && first.id==original.id && second.title=="B")
 precondition(store.collections.likes[0].title==first.title && store.collections.history[0].caption==first.caption && store.collections.playlists[0].entries[0].title=="My custom name" && store.collections.playlists[0].entries[0].caption==first.caption)
 print("PASS verified projection across bookmarks/likes/history/playlist, other child and custom title preserved")
 let trial=PricoveryClip(url:"https://site.test/feed?category=x",title:"",thumbnail:nil,accountSource:"https://site.test/feed?category=x")
 precondition(!store.add(trial,profile:owner,actual:nil))
 let media=URL(string:"https://cdn.test/c.mp4")!
 precondition(store.add(trial,profile:owner,actual:media) && store.setLike(trial,profile:owner,actual:media,liked:true))
 precondition(store.items.first?.target==media.absoluteString && store.items.first?.title=="site.test" && store.items.first?.kind=="directVideo")
 let media2=URL(string:"https://cdn.test/d.mp4")!
 precondition(store.add(trial,profile:owner,actual:media2) && store.items.contains{$0.target==media.absoluteString} && store.items.contains{$0.target==media2.absoluteString})
 print("PASS titleless playable listing trials saved separately using decoded resource, not rotating listing")
 let reopened=PricoveryBookmarks();reopened.sync([.init(id:owner),.init(id:other)],current:owner);precondition(reopened.items.contains{$0.title=="Verified title"});print("PASS durable reopen")
 var wrong=updated;wrong.accountSource="https://site.test/feed?a=2";precondition(store.projectVerifiedMetadata(from:a,to:wrong,profile:owner).contains("unchanged"))
 precondition(store.projectVerifiedMetadata(from:a,to:updated,profile:other).contains("unchanged"));print("PASS wrong profile and same-host other source rejected")
 var secondUpdate=updated;secondUpdate.title="Never commit";let groups=fixtureRoot.appendingPathComponent("PricoveryBookmarks",isDirectory:true).appendingPathComponent("groups-"+owner.uuidString+".json")
 try FileManager.default.removeItem(at:groups);try FileManager.default.createDirectory(at:groups,withIntermediateDirectories:true)
 precondition(store.projectVerifiedMetadata(from:updated,to:secondUpdate,profile:owner).contains("not saved"));precondition(store.items.first{$0.child==0}?.title=="Verified title");print("PASS failed preflight retains original in both stores")
 try FileManager.default.removeItem(at:groups)
 precondition(store.markCorrectedAssetStale(a,profile:owner).contains("4 saved records"));let corrected=store.items.first{$0.child==0}!;precondition(corrected.target==original.target && corrected.kind=="image" && corrected.metadataNotice != nil && store.items.first{$0.child==1}?.metadataNotice==nil);print("PASS exact corrected photo stale marker, no conversion of saved photos")

}
try await exercise()
'''
if 'func projectVerifiedMetadata(' not in body:
    # Old implementation updated live Tapes only, so actual saved row remains
    # unchanged after the simulated source observation. The desired contract fails.
    checks='''
@MainActor func exercise() throws {
 let owner=UUID(),store=PricoveryBookmarks();store.sync([.init(id:owner)],current:owner)
 let a=PricoveryClip(url:"https://cdn.test/a.jpg",title:"Original",thumbnail:nil,kind:"image",accountSource:"https://site.test/feed",postLink:"https://site.test/post/42",child:0)
 precondition(store.add(a,profile:owner,actual:nil))
 var observed=a;observed.title="Verified title";observed.labelledTitle=true
 let applied=store.items[0].title==observed.title
 print((applied ? "PASS" : "FAIL")+" verified Tapes observation reaches existing saved record")
 exit(applied ? 0 : 1)
}
try await exercise()
'''

with tempfile.TemporaryDirectory() as work:
 f=Path(work)/'fixture.swift';f.write_text(pre+'let fixtureRoot=URL(fileURLWithPath:'+repr(work).replace("'",'"')+')\n@MainActor final class PricoveryBookmarks:'+body+checks)
 subprocess.run([sys.argv[2] if len(sys.argv)>2 else 'swift',str(f)],check=True)
