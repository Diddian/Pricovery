"""Extract exact saved entry identity and replay matcher, exercise with Foundation-only fixtures.
Native file protection, UI and real WebKit playback require device acceptance.
"""
from pathlib import Path
import sys, tempfile, subprocess
p=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'Palladium/Views/ContentView.swift'
s=p.read_text(); storage=s.split('final class PricoveryBookmarks:',1)[1].split('struct PricoveryBookmarkList:',1)[0]
entry=storage[storage.index('    struct Entry:'):storage.index('    struct Playlist:')]
# Hash replaced with lossless identity in fixture (not production). Real stableKey extracted.
clip=s[s.index('    var stableKey: String {'):s.index('    func allowsPlayback(')]
recover=s[s.index('    static func refreshedResource('):s.index('    func retrySavedResource(')]
start = '    fileprivate nonisolated static func postIdentity(' if '    fileprivate nonisolated static func postIdentity(' in storage else '    nonisolated static func postIdentity('
end = '    fileprivate nonisolated static func sourceTitle(' if '    fileprivate nonisolated static func sourceTitle(' in storage else '    nonisolated static func sourceTitle('
identity=storage[storage.index(start):storage.index(end) if end in storage else storage.index('    private func makeEntry(')] if 'static func postIdentity(' in storage else ''
pre='''import Foundation
struct PricoveryProfilePolicy { static func youtubeID(_ text:String)->String? {nil} }
struct PricoveryClip {var url:String; var title:String; var thumbnail:String?; var kind:String?=nil; var accountSource:String?=nil; var postLink:String?=nil; var originalPage:String?=nil; var galleryID:String?=nil; var child:Int?=nil; var gallery:[PricoveryClip]?=nil;var id:String {galleryID ?? url}; var isImage:Bool {kind=="image"}}
'''
# extensions on Clip preserve source implementation
pre+='extension PricoveryClip {\n'+clip+'}\nstruct PricoveryBookmarks {\n nonisolated static func fingerprint(_ text:String)->String {text}\n'+entry+identity+'}\nstruct PricoveryFeedModel {static func webURL(_ s:String)->URL?{URL(string:s)}\n'+recover+'}\n'
new='static func postIdentity(' in storage
if new:
 test='''
let p=UUID(), source="https://site.test/feed?a=1", post="https://site.test/post/42"
func asset(_ url:String,_ child:Int,_ scope:String)->PricoveryClip { .init(url:url,title:"",thumbnail:nil,kind:"image",accountSource:scope,postLink:post,child:child) }
let x=asset("https://cdn.test/a.jpg?token=old",0,source), y=asset("https://cdn.test/b.jpg",1,source), z=asset("https://cdn.test/a.jpg?token=new",0,"https://site.test/feed?a=2")
func saved(_ c:PricoveryClip)->PricoveryBookmarks.Entry { let k=PricoveryBookmarks.assetIdentity(c);return .init(id:k,owner:p,title:"",target:c.url,kind:c.kind,sourceKey:c.accountSource,linked:false,saved:Date(),post:c.postLink,child:c.child,postIdentity:PricoveryBookmarks.postIdentity(c),assetIdentity:k,legacyPostIdentity:c.stableKey,posterIdentity:k) }
let a=saved(x),b=saved(y),c=saved(z)
precondition(a.id != b.id && a.id != c.id && a.postKey == b.postKey && a.postKey != c.postKey)
precondition(PricoveryBookmarks.samePost(a,b) && !PricoveryBookmarks.sameAsset(a,b) && !PricoveryBookmarks.samePost(a,c))
let old=PricoveryBookmarks.Entry(id:x.stableKey,owner:p,title:"Original",target:x.url,kind:x.kind,sourceKey:source,linked:false,saved:Date(),post:post,child:0)
let oldBytes=try JSONEncoder().encode(old);let reopened=try JSONDecoder().decode(PricoveryBookmarks.Entry.self,from:oldBytes)
precondition(reopened.id==old.id && PricoveryBookmarks.sameAsset(reopened,a) && !PricoveryBookmarks.sameAsset(reopened,b))
print("PASS exact child IDs, per-source post reactions, legacy decoding and exact migration")
var row=x; row.gallery=[y,asset("https://cdn.test/a.jpg?token=new",1,source)]
precondition(PricoveryFeedModel.refreshedResource(a,in:[row])?.url.hasSuffix("token=new") == true)
row.postLink="https://site.test/post/99";precondition(PricoveryFeedModel.refreshedResource(a,in:[row])==nil)
row.postLink=post;precondition(PricoveryFeedModel.refreshedResource(a,in:[row,row])==nil)
print("PASS exact post/asset refreshed after token rotation and reordering; wrong post/ambiguous row rejected")
'''
else:
 test='''let p=UUID();let post="https://site.test/post/42";let c=PricoveryClip(url:"https://cdn.test/a.jpg?token=new",title:"",thumbnail:nil,kind:"image",postLink:"https://site.test/post/99");let e=PricoveryBookmarks.Entry(id:"old",owner:p,title:"",target:"https://cdn.test/a.jpg?token=old",kind:"image",sourceKey:nil,linked:false,saved:Date(),post:post,child:0);if PricoveryFeedModel.refreshedResource(e,in:[c]) != nil { print("FAIL wrong post admitted") } else { print("PASS wrong post rejected") }'''
with tempfile.TemporaryDirectory() as work:
 f=Path(work)/'fixture.swift';f.write_text(pre+test)
 subprocess.run([sys.argv[2] if len(sys.argv)>2 else 'swift',str(f)],check=True)
clear=storage.split('func clearHistory()',1)[1].split('func createList',1)[0]
assert 'guard !unreadable, edit(' in clear, 'FAIL cache deletion can run after rejected history write'
assert 'posterKey' in clear
print('PASS cache cleanup requires committed history clear and readable shared references (source guard)')
