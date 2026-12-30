#!/usr/bin/env python3
"""Exercise exact B17 gesture policy and inspect snapshot/navigation ownership; no native simulator needed."""
from pathlib import Path
import subprocess, tempfile,sys
p=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'Palladium/Views/ContentView.swift'
s=p.read_text()
checks={
'real prior screen captured before tab switch': 'window.drawHierarchy(in:window.bounds,afterScreenUpdates:false)' in s and 'returnSnapshot:libraryBackSnapshot' in s and 'libraryBackSnapshot = captureBackSnapshot()' in s,
'Library and default preserve their prior snapshot and return to Library':'backSnapshot:context.returnSnapshot' in s and 'backSnapshot:libraryBackSnapshot' in s and 'closeTapeContext()\n        selectedTab = .downloads' in s,
'only commit after animation completion':'completionCriteria:.logicallyComplete' in s and 'guard edgeFinishing else { return }\n            onBack()' in s,
'cancellation restores offset and does not change model':'guard commit else { cancelEdge(); return true }' in s and 'edgeOffset = 0' in s and '.scrollDisabled(model.scrubbingID != nil || edgeIntent == .back || edgeFinishing)' in s,
'interruption and profile/privacy guard':'if edgeIntent == .back && !edgeFinishing { cancelEdge() }' in s and 'if phase != .active { libraryBackSnapshot = nil; tapeContext?.returnSnapshot = nil }' in s,
'real current screen follows gesture and prior image hidden to accessibility':'feedContent.offset(x:edgeOffset)' in s and 'Image(uiImage:snapshot)' in s and '.allowsHitTesting(false).accessibilityHidden(true)' in s,
'no fake image on first launch/rotation':'if !canPreview(frame) { onBack(); edgeFinishing = false; return true }' in s,
'leading context title no gray slab, accessible Back':'Label(origin.title,systemImage:"chevron.left")' in s and '.frame(minHeight:44).contentShape(Rectangle())' in s and '.padding(.horizontal,16).background(.black.opacity(0.55))' not in s,
'keep native other NavigationStack and explicit tab/back':'NavigationStack {' in s and 'TabView(selection: tapeTabSelection)' in s and 'Button(action:onBack)' in s,
'reduce motion': 'reduceMotion ? 0.08 : 0.18' in s and 'reduceMotion ? 0 : 20*(1-progress)' in s,
}
for k,v in checks.items():print('PASS' if v else 'FAIL',k)
print('source',sum(checks.values()),'/',len(checks))
if 'static func interactiveStart(' not in s:raise SystemExit(1)
a=s.index('private enum PricoveryTapeNavigation');b=s.index('\n@MainActor',a);policy=s[a:b]
fixture=policy+'''\nimport Foundation
func test(_ value:Bool,_ name:String){ precondition(value,name); print("PASS",name) }
func starts(_ x:Double,_ y:Double,_ dx:Double,_ dy:Double,_ scrub:Bool=false)->Bool{PricoveryTapeNavigation.interactiveStart(x:x,y:y,dx:dx,dy:dy,height:820,scrubbing:scrub)}
func finish(_ dx:Double,_ predicted:Double,_ scrub:Bool=false)->Bool{PricoveryTapeNavigation.shouldFinish(dx:dx,predicted:predicted,width:390,scrubbing:scrub)}
test(starts(8,220,16,2),"early edge tracking")
test(!starts(25,220,80,0),"center gallery swipe remains")
test(!starts(8,220,18,30),"vertical paging remains")
test(!starts(8,748,80,0),"timeline zone remains")
test(!starts(8,220,80,0,true),"scrubbing remains")
test(!starts(8,220,-25,0),"leftward swipe remains")
test(PricoveryTapeNavigation.progress(dx:195,width:390)==0.5,"proportional preview follows finger")
test(PricoveryTapeNavigation.progress(dx:-10,width:390)==0 && PricoveryTapeNavigation.progress(dx:500,width:390)==1,"clamp reversal and overdrag")
test(!finish(65,80),"short drag cancels")
test(finish(150,160),"distance completes")
test(finish(70,225),"fast flick completes")
test(!finish(150,70),"reverse cancelling intent")
test(!finish(200,350,true),"active scrub blocks commitment")
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'policy.swift';f.write_text(fixture);exe=Path(d)/'policy';subprocess.run(['swiftc',str(f),'-o',str(exe)],check=True);subprocess.run([str(exe)],check=True)
if not all(checks.values()):raise SystemExit(1)
