#!/usr/bin/env python3
"""Read exact source and exercise the real pure contextual selection/edge policy with synthetic records."""
from pathlib import Path
import subprocess, tempfile, sys
root = Path(__file__).resolve().parents[1]
source = Path(sys.argv[1]) if len(sys.argv)>1 else root/'Palladium/Views/ContentView.swift'
s = source.read_text()
t = (source.parent/'Tabs/SavedDownloadsTabView.swift').read_text()
def extract(start):
    n=s.index(start); b=s.index('{',n); depth=1; i=b+1
    while depth:
        if s[i]=='{':depth+=1
        elif s[i]=='}':depth-=1
        i+=1
    return s[n:i]
checks={
    'Explore opens canonical Tapes when unfiltered; matching context when filtered':'play(clip.id,results)' in extract('private struct PricoveryExplore: View') and 'feed.jump(selected)' in extract('private func openExploreTapes') and 'player.startContext(ordered,selected:selected)' in extract('private func openExploreTapes'),
    'actual liked grid routes full collection through Tapes':'onPlayLiked(entries,entry.id)' in s and 'onPlayLiked:openLikedTapes' in s,
    'both Library and filtered Explore create isolated playback':'.init(origin:.library, owner:feed.profileID' in s and 'PricoveryFeedModel(replayProfile:feed.activeProfile)' in extract('private func openLikedTapes') and 'case library, explore' in s,
    'Explore query/anchor retained and tail loads earlier':'scrollPosition(id:$model.exploreAnchor,anchor:.top)' in s and 'remaining <= FeedRefillWindow.exploreThreshold' in extract('func requestExploreRefill') and 'autoRefresh.offer(' in extract('func requestExploreRefill'),
    'profile change and explicit tab departure close context':'if tab != .discover { closeTapeContext() }' in s and '.onChange(of:feed.profileID) { _,_ in' in s and 'normalTapesReturnTab = .downloads\n                closeTapeContext()' in s,
    'new independent player avoids persisted profile bootstrap':'init(replayProfile: PricoveryProfile? = nil)' in s and 'replaying = true\n            loadExclusions()' in s and 'guard !replaying else { return }' in extract('private func saveProfiles()'),
    'no default warm cache/route learned state mutations':'guard !replaying else { return }' in extract('private func saveWarmCache(') and 'guard !replaying else { return }' in extract('private func reward('),
    'no automatic refills or accidental context sync/persist':'!replaying && (prefs.object(forKey:"pricovery.continuous")' in s and 'guard !contextual else { return }' in extract('private func syncLibrary()'),
    'no implicit viewed history': 'guard !replaying, enabled' in extract('private func markViewed('),
    'full collection retained across failed media':'if !replaying, !dragLock, selectedByUser != id' in s,
    'full collection retained beyond 48':'if !replaying && index > 48' in s,
    'back before horizontal gallery change, scrub protected':'if endEdge(value,frame:frame) { return }' in s and 'model.selectChild(value.translation.width' in s and 'scrubbing:model.scrubbingID != nil' in s,
    'context header and no training mutation controls':'contextHeader(contextOrigin)' in s and 'if contextual { contextMore(clip) } else { more(clip) }' in s and 'if !contextual { feedbackAction(clip,positive:false,liked:false)' in s and 'saved = interest(clip,positive:true,toggle:toggle)' in extract('private func like(') and 'guard model.selected == clip.id, !contextual' in extract('private func interest(') and 'lesson.hasVerifiedControl' in extract('private func interest(') and 'Link(destination:' not in extract('private func contextMore('),
    'existing Library controls and titles preserved with bottom picker':'Picker("Collection",selection:$position.section)' in s and '.safeAreaInset(edge:.bottom,spacing:0)' in s and '["Bookmarks","Liked","History","Playlists"]' in s and '.navigationTitle("Library")' in t and '.topBarLeading' in t,
    'two-column saved grid remains row recycled':'let j = i * 2' in s and 'savedTile(items[j+1])' in s,
    'explicit store changes only current owner':'guard owner == entry.owner else { return false }' in extract('fileprivate func setSavedLike(') if 'fileprivate func setSavedLike(' in s else False,
    'saved collections use scoped replay, download folder and playlist retained':'onPlayLiked(entries,entry.id)' in s and 'startLikedContext(' in s and 'SavedDownloadsFolderView' in t and '.onMove { from,to in store.move' in s,
}
for name,passed in checks.items():print(('PASS' if passed else 'FAIL'), name)
print('source',sum(checks.values()),'/',len(checks))
if 'private enum PricoveryTapeNavigation' not in s or 'func startLikedContext(' not in s:
    raise SystemExit(1)
# Real production pure methods copied verbatim, only synthetic model/type stubs around them.
policy=extract('private enum PricoveryTapeNavigation')+'\n'+extract('private struct PricoveryExplorePosition').replace('private struct','struct',1)+'\n'+extract('struct PricoveryLibraryPosition')
methods='\n'.join(extract(n) for n in ('func startContext(', 'func startLikedContext('))
fixture=r'''
import Foundation
struct PricoveryProfile { let sources:[Source]; struct Source { let url:String } }
struct PricoveryBookmarks {
    struct Entry { let id:String; let owner:UUID; let title:String; let target:String; let kind:String?; let sourceKey:String?; let linked:Bool; let post:String?; let child:Int?; var siteLabel:String?=nil; var caption:String?=nil }
    static func fingerprint(_ s:String)->String { s }
}
struct PricoveryClip { let url:String; let title:String; var thumbnail:String?; var kind:String?=nil; var accountSource:String?=nil; var linkedVideo:Bool?=nil; var postLink:String?=nil; var caption:String?=nil; var child:Int?=nil; var replayIdentity:String?=nil; var siteLabel:String?=nil; var id:String { replayIdentity ?? url } }
final class PricoveryFeedModel {
    let profileID=UUID(); let activeProfile=PricoveryProfile(sources:[.init(url:"https://example.test")]); var replaying=true; var clips:[PricoveryClip]=[]; var selected:String?; var contextualEntries:[String:PricoveryBookmarks.Entry]=[:]; var contextualRetry:[String:UUID]=[:]; var contextualRecovered=Set<String>()
    static func webURL(_ s:String)->URL? { guard let url=URL(string:s), url.scheme=="https",url.host != nil else{return nil};return url }
    METHODS
}
POLICY
func test(_ value:Bool,_ label:String){ precondition(value,label); print("PASS",label) }
let m=PricoveryFeedModel()
let entries=(0..<150).map{ i in PricoveryBookmarks.Entry(id:"saved\(i)",owner:m.profileID,title:"",target: i<2 ? "https://example.test/same.mp4" : "https://example.test/\(i).mp4",kind:"directVideo",sourceKey:"https://example.test",linked:false,post:nil,child:nil) }
test(m.startLikedContext(entries,selected:"saved70"),"liked context accepts 150 and requested start")
test(m.clips.map(\.id)==entries.map(\.id) && m.selected=="saved70","exact order and identity including same target twice")
test(m.clips[0].url==m.clips[1].url && m.clips[0].id != m.clips[1].id,"duplicate media target no collision")
let alien=PricoveryBookmarks.Entry(id:"alien",owner:UUID(),title:"",target:"https://example.test/x.mp4",kind:nil,sourceKey:nil,linked:false,post:nil,child:nil)
test(!m.startLikedContext(entries+[alien],selected:"alien") && m.selected=="saved70","other owner rejected atomically")
test(!m.startLikedContext(entries+[entries[0]],selected:"saved0") && m.clips.count==150,"duplicate saved ID atomically refused")
test(!m.startLikedContext(entries,selected:"missing") && m.clips.count==150,"unknown selection refused")
let malformed=PricoveryBookmarks.Entry(id:"invalid",owner:m.profileID,title:"",target:"file:///secret",kind:nil,sourceKey:nil,linked:false,post:nil,child:nil)
test(!m.startLikedContext(entries+[malformed],selected:"saved0"),"non-web target rejected")
let explore=[PricoveryClip(url:"https://example.test/one",title:"",thumbnail:nil),PricoveryClip(url:"https://example.test/two",title:"",thumbnail:nil)]
test(m.startContext(explore,selected:explore[1].id) && m.clips.map(\.id)==explore.map(\.id),"Explore exact filtered order and selected entry")
let e=PricoveryExplorePosition(owner:m.profileID,query:"cat",orderedIDs:["a","b","c","d"],anchor:"b")
test(e.restoredAnchor(in:["a","b","c"])=="b","exact Explore anchor")
test(e.restoredAnchor(in:["a","c"])=="c","nearest surviving Explore anchor")
test(e.restoredAnchor(in:[])==nil,"no fake anchor in empty result")
let l=PricoveryLibraryPosition(owner:m.profileID,section:"Playlists",playlistID:UUID(),anchorID:"b",orderedIDs:["a","b","c"])
test(l.restoredAnchor(in:["a"])=="a","nearest surviving Library playlist anchor")
m.replaying=false;test(!m.startContext(explore,selected:explore[0].id),"default feed cannot load contextual collection")
func edge(_ x:Double,_ y:Double,_ dx:Double,_ dy:Double,_ scrub:Bool=false)->Bool{PricoveryTapeNavigation.edgeBack(x:x,y:y,dx:dx,dy:dy,height:800,scrubbing:scrub)}
test(edge(16,200,80,10),"narrow leading right horizontal intent")
test(!edge(25,200,80,0),"non-edge gallery swipe preserved")
test(!edge(10,200,-90,0),"leftward preserved")
test(!edge(10,200,90,90),"vertical intent preserved")
test(!edge(10,200,20,0),"short drag ignored")
test(!edge(10,740,110,0),"timeline bottom zone protected")
test(!edge(10,200,110,0,true),"active scrub protected")
'''.replace('METHODS',methods).replace('POLICY',policy)
with tempfile.TemporaryDirectory() as d:
    f=Path(d)/'context.swift'; f.write_text(fixture)
    subprocess.run(['swiftc',str(f),'-o',str(Path(d)/'context')],check=True)
    subprocess.run([str(Path(d)/'context')],check=True)
if not all(checks.values()):raise SystemExit(1)
