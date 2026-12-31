"""Portable exact Swift Explore search owner; native UI test is separate.
Same fixture on old/new source; predeclared metadata and privacy checks.
"""
from pathlib import Path
import tempfile,subprocess,sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
display='enum PricoveryDisplayMetadata {'+s.split('private enum PricoveryDisplayMetadata {',1)[1].split('\n}\n',1)[0]+'\n}\n'
has_new='private enum PricoveryLoadedSearch {' in s
if has_new:
 helper='enum PricoveryLoadedSearch {'+s.split('private enum PricoveryLoadedSearch {',1)[1].split('\n}\n\nprivate struct PricoveryClip:',1)[0]+'\n}\n'
 method='func matchesLoadedSearch('+s.split('    func matchesLoadedSearch(',1)[1].split('    var topicTitle:',1)[0]
else:
 helper='';method=''
clip='''struct Clip {
 let id:String
 var url="https://delivery.fixture.test/item.mp4"
 var title=""
 var caption:String?=nil
 var creator:String?=nil
 var displayTopics:[String]=[]
 var accountSource:String?=nil
 var originalPage:String?=nil
 var postLink:String?=nil
 var siteLabel:String?=nil
 private var displayAddresses:[String?] {[accountSource,originalPage,postLink,url]}
 var displaySiteName:String {PricoveryDisplayMetadata.label(siteLabel,addresses:displayAddresses)}
 var displayTitle:String {PricoveryDisplayMetadata.caption(title,site:displaySiteName,addresses:displayAddresses)}
 var displayCaption:String? {caption.map{PricoveryDisplayMetadata.caption($0,site:displaySiteName,addresses:displayAddresses)}}
 '''+method+'}\n'
# Extract the exact production results expression with only state references substituted.
results=s.split('    private var results: [PricoveryClip] {',1)[1].split('\n    }',1)[0]+'\n    }\n' 
assert 'model.pages' in results and 'model.exploreQuery' in results
results=('struct Position { let owner:UUID; let query:String; let orderedIDs:[String] }\n'
         'func results(_ queryText:String,_ rows:[Clip],position:Position?=nil,profileID:UUID=UUID())->[Clip] {'
         +results.replace('model.exploreQuery','queryText').replace('model.pages','rows').replace('model.profileID','profileID'))
fixture=r'''
let a=Clip(id:"a",title:"Vinh-Loi – Café poster",caption:"學習廣東話 #MotionDesign @KÜNSTLER",creator:"Studio I",displayTopics:["packaging"],accountSource:"https://instagram.com/fooddesign/",siteLabel:"Vinh-Loi")
let b=Clip(id:"b",title:"Street music rehearsal",caption:"Contemporary drums",creator:nil,displayTopics:[],accountSource:"https://www.youtube.com/@drum_Lab/shorts",siteLabel:"YouTube")
let c=Clip(id:"c",title:"NIGHT SERIES",caption:nil,creator:nil,displayTopics:[],postLink:"https://www.tiktok.com/@night.creator/video/1234?token=SECRETXYZ")
let d=Clip(id:"d",title:"",caption:nil,creator:nil,displayTopics:[],postLink:"https://arbitrary.fixture.test/creator/fakename?signature=SIGNATUREXYZ")
let e=Clip(id:"e",title:"",caption:nil,creator:nil,displayTopics:[],postLink:"https://x.com/realartist/status/123456")
let f=Clip(id:"f",title:"",caption:nil,creator:nil,displayTopics:[],accountSource:"https://www.instagram.com/reels/")
let g=Clip(id:"g",url:"invalid-url")
let h=Clip(id:"h",title:"Quiet synthesis",caption:"ＦＵＬＬＷＩＤＴＨ",creator:nil)
let rows=[a,b,c,d,e,f,g,h]
let cases:[(String,String,[String])]=[
 ("tags","PACKAGING",["a"]),("creator","studio i",["a"]),("display title","poster",["a"]),
 ("diacritic","cafe",["a"]),("CJK substring","廣東話",["a"]),("raw hashtag","#MotionDesign",["a"]),("raw mention","@kunstler",["a"]),
 ("YouTube account route","@drum_lab",["b"]),("TikTok post handle","night.creator",["c"]),
 ("explicit Instagram profile source","@fooddesign",["a"]),("X verified status route","@realartist",["e"]),
 ("site label","vinh-loi",["a"]),("origin hostname","tiktok.com",["c"]),
 ("multi-term split across fields","drum rehearsal",["b"]),("full width folding","fullwidth",["h"]),
 ("missing metadata no false result","fakename",[]),("query secret excluded","SECRETXYZ",[]),("arbitrary signature excluded","SIGNATUREXYZ",[]),
 ("reserved Instagram route not user alias","@reels",[]),("unknown display site not made up","website",[]),
 ("no match","nonexistent_search_321",[]),("empty query preserves feed order","   ",rows.map(\.id)),("marker only preserves order","#@",rows.map(\.id)),
 ("ordered multi-match existing sequence","music",["b"])
]
var passed=0
for (name,query,expected) in cases {
 let actual=results(query,rows).map(\.id)
 let ok=actual==expected
 print((ok ? "PASS " : "FAIL ")+name+" expected=\(expected) actual=\(actual)")
 if ok {passed+=1}
}
let load=(0..<240).map{rows[$0%rows.count]}
var samples:[Double]=[]
for q in ["music","cafe","@drum","#motion","廣東話","nonexistent","@night","drum rehearsal"] {
 let t=ProcessInfo.processInfo.systemUptime
 _=results(q,load)
 samples.append((ProcessInfo.processInfo.systemUptime-t)*1000)
}
print("240-row local search ms",samples.map{String(format:"%.2f",$0)}.joined(separator:","))
print("RESULT \(passed)/\(cases.count)")
exit(passed==cases.count ? 0 : 1)
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'fixture.swift';p.write_text('import Foundation\n'+display+helper+clip+results+fixture)
 # actual source integration is checked independently of host logic
 if has_new:
  assert ('play(clip.id,results)' in s or 'play(clip.id)' in s) and 'GridItem(.flexible(),spacing:2),GridItem(.flexible(),spacing:2)' in s
  assert 'Search loaded posts' in s and 'No matching loaded posts' in s and '.scrollPosition(id:$model.exploreAnchor,anchor:.top)' in s
  assert 'model.pages.filter { $0.matchesLoadedSearch(query) }' in s
 sys.exit(subprocess.run(['swift',str(p)]).returncode)
