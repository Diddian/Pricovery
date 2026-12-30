"""Exercise the actual production policy and queue insertion with a lightweight Swift fixture."""
from pathlib import Path
import subprocess, tempfile
s=Path("Palladium/Views/ContentView.swift").read_text()
a=s.index("    var relatedDirections: [FeedDirection]? = nil"); b=s.index("\n    mutating func setMovements",a)
policy=''
a=s.index("        if relatedPriority.contains(relatedKey(clip)), !dragLock, scrubbingID == nil,"); b=s.index("        reportClip(clip,.playable)",a)
insert=s[a:b]
harness = 'import Foundation\nenum FeedDirection { case auto, down, up, left, right, next, links }\nstruct Plan { let movements: [FeedDirection]\n__POLICY__\n}\nstruct Clip: Equatable { let id: String; var stableKey:String { id } }\nfunc relatedKey(_ clip:Clip)->String { clip.stableKey }\nfunc queue(_ clips0:[Clip],_ clip:Clip, selected:String?,relatedAnchor:String?,relatedPriority:Set<String>,dragLock:Bool=false,scrubbingID:String?=nil)->[String]{\nvar clips=clips0\n__INSERT__\nreturn clips.map(\\.id)\n}\nfunc C(_ v:[String])->[Clip]{v.map{Clip(id:$0)}}\nlet old=C(["history","liked","usual1","usual2"])\nlet cases:[(String,Bool)]=[\n\n("validated related immediately follows liked",queue(old,Clip(id:"related"),selected:"liked",relatedAnchor:"liked",relatedPriority:["related"])==["history","liked","related","usual1","usual2"]),\n("ordinary future preserves fallback",queue(old,Clip(id:"other"),selected:"liked",relatedAnchor:"liked",relatedPriority:["related"])==["history","liked","usual1","usual2","other"]),\n("do not disturb current drag",queue(old,Clip(id:"related"),selected:"liked",relatedAnchor:"liked",relatedPriority:["related"],dragLock:true)==["history","liked","usual1","usual2","related"]),\n("do not reorder unrelated selected post",queue(old,Clip(id:"related"),selected:"usual1",relatedAnchor:"liked",relatedPriority:["related"])==["history","liked","usual1","usual2","related"]),\n("related sequence remains ordered",queue(C(["history","liked","related1","usual1"]),Clip(id:"related2"),selected:"related1",relatedAnchor:"liked",relatedPriority:["related1","related2"])==["history","liked","related1","related2","usual1"])]\nfor (label,ok) in cases{print((ok ? "PASS " : "FAIL ")+label)}\nexit(cases.allSatisfy{$0.1} ? 0:1)\n'
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/"related.swift"
    p.write_text(harness.replace("__POLICY__",policy).replace("__INSERT__",insert))
    subprocess.run(["swift",str(p)],check=True)
