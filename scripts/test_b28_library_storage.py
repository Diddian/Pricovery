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
struct PricoveryDisplayMetadata {static func nonblank(_ s:String?)->String?{s}}
struct PricoveryFeedModel {static func webURL(_ s:String)->URL?{URL(string:s)}}
struct PricoveryClip {var url:String; var title:String;var thumbnail:String?;var kind:String?=nil;var accountSource:String?=nil;var postLink:String?=nil;var galleryID:String?=nil;var child:Int?=nil;var gallery:[PricoveryClip]?=nil;var siteLabel:String?=nil;var linkedVideo:Bool?=nil;var interestTags:[String]=[];var labelledTitle:Bool?=nil;var labelledCaption:Bool?=nil;var caption:String?=nil;var id:String{galleryID ?? url};var isImage:Bool{kind=="image"}}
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
 let preserved=store.items.count==2
 print((preserved ? "PASS" : "FAIL")+" two children persist separately")
 store.markViewed(a,profile:owner,actual:nil);store.markViewed(b,profile:owner,actual:nil)
 let folder=fixtureRoot.appendingPathComponent("PricoveryBookmarks",isDirectory:true)
 let groups=folder.appendingPathComponent("groups-"+owner.uuidString+".json")
 // Force an atomic write to fail by replacing the destination with a directory; the store remains open with prior state.
 try FileManager.default.removeItem(at:groups);try FileManager.default.createDirectory(at:groups,withIntermediateDirectories:true)
 let before=store.collections.history.count;store.clearHistory();try await Task.sleep(nanoseconds:50_000_000)
 let count=await PricoveryPosterDisk.shared.clears
 let retained=store.collections.history.count==before && count==0
 print((retained ? "PASS" : "FAIL")+" failed history clear retains records and cached stills")
 if preserved && retained {print("PASS real persistence and deterministic failure guard")}
 else {exit(1)}
 try FileManager.default.removeItem(at:groups)
 store.clearHistory();try await Task.sleep(nanoseconds:50_000_000)
 let committed=await PricoveryPosterDisk.shared.clears
 precondition(store.collections.history.isEmpty && committed==1)
 let reopened=PricoveryBookmarks();reopened.sync([.init(id:owner),.init(id:other)],current:owner)
 precondition(reopened.items.count==2)
 reopened.select(other);precondition(reopened.items.isEmpty && reopened.collections.history.isEmpty)
 print("PASS successful history clear, durable exact bookmarks, profile isolation")
}
try await exercise()
'''
with tempfile.TemporaryDirectory() as work:
 f=Path(work)/'fixture.swift';f.write_text(pre+'let fixtureRoot=URL(fileURLWithPath:'+repr(work).replace("'",'"')+')\n@MainActor final class PricoveryBookmarks:'+body+checks)
 subprocess.run([sys.argv[2] if len(sys.argv)>2 else 'swift',str(f)],check=True)
