"""Portable real gesture policy + integration assertions (native UI requires device)."""
import subprocess, tempfile, pathlib, sys
p=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).resolve().parents[1]/'Palladium/Views/ContentView.swift'
s=p.read_text()
a=s.index('private enum PricoveryTapeNavigation'); b=s.index('\n@MainActor',a)
fixture='import Foundation\n'+s[a:b]+"""
func starts(_ x:Double=100,_ y:Double=160,_ dx:Double=2,_ dy:Double=20, first:Bool=true,contextual:Bool=false, clean:Bool=false,scrub:Bool=false,refresh:Bool=false)->Bool{
PricoveryTapeNavigation.pullStarts(x:x,y:y,dx:dx,dy:dy,width:390,height:820,first:first,contextual:contextual,clean:clean,scrubbing:scrub,refreshing:refresh)}
func ends(_ dx:Double=4,_ dy:Double=80,eligible:Bool=true,owns:Bool=true,first:Bool=true,scrub:Bool=false)->Bool{
PricoveryTapeNavigation.pullCompletes(dx:dx,dy:dy,eligible:eligible,ownsOrigin:owns,first:first,scrubbing:scrub)}
let cases:[(String,Bool)]=[
("first-item pull",starts()),("later item excluded",!starts(first:false)),
("contextual excluded",!starts(contextual:true)),("clean mode excluded",!starts(clean:true)),
("active scrub excluded",!starts(scrub:true)),("active refresh coalesced",!starts(refresh:true)),
("edge remains owned",!starts(8)),("action control zone",!starts(365)),("timeline zone",!starts(130,780)),
("upward paging intact",!starts(100,160,1,-80)),("sideways gallery intact",!starts(100,160,70,20)),
("commit",ends()),("short pull",!ends(2,60)),("diagonal",!ends(90,80)),
("cancelled origin",!ends(owns:false)),("later item",!ends(first:false)),
("scrub acquired mid-gesture",!ends(scrub:true)),("non-eligible gesture",!ends(eligible:false))]
for (name,value) in cases {precondition(value,name); print("PASS",name)}
"""
with tempfile.TemporaryDirectory() as d:
 d=pathlib.Path(d); f=d/'policy.swift'; f.write_text(fixture)
 subprocess.run(['swiftc',str(f),'-o',str(d/'test')],check=True)
 subprocess.run([str(d/'test')],check=True)
checks={
 'single explicit pager refresh':'The pager owns one refresh gesture' in s and 'pullCompletes(dx:' in s,
 'coalesced refresh':'guard enabled, scrubbingID == nil, !refreshInProgress else' in s,
 'shared visible phases':s.count('model.acquisitionStatus')>=2 and '"gallery.acquisitionStatus"' in s and '"tapes.acquisitionStatus"' in s,
 'configured session replay route':'if source.useSession { model.retryListing(owner) }' in s and 'exitAfterWebsiteTrial = true' in s and 'showBrowser = false' in s,
 'correction enters source teaching':'pendingPairTeach = snapshot.entry' in s and 'model.openBrowser(owner,openOriginal:true)' in s,
 'staged extra examples and seed check':'draft:correctionPairDraft' in s and 'pairs.contains(where:{ $0.poster.id == snapshot.seed?.id' in s,
}
for name,ok in checks.items():print('PASS' if ok else 'FAIL',name)
assert all(checks.values())
