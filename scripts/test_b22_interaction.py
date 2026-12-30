"""Portable exact source integration and direction state, no live websites."""
from pathlib import Path
import sys, subprocess, tempfile
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]
s=(root/'Palladium/Views/ContentView.swift').read_text()
header=s.split('private var feedHeader:',1)[1].split('private func contextHeader',1)[0]
profile=header.split('}.tint(.primary).accessibilityLabel("Feed profile")',1)
workspace=s.split('private struct PricoverySourceWorkspace:',1)[1].split('private enum DiscoverPanel',1)[0]
confirm=s.split('private func confirmPick()',1)[1].split('private func sectionAlert',1)[0]
checks={
'plain For You profile trigger':len(profile)>1 and 'PricoveryGlassChrome' not in profile[1].split('Spacer(minLength:8)',1)[0],
'direct Original uses browser before native teaching': 'if let original = model.originalWebsite {\n                    PricoveryBrowserView' in s and 'startingPost:original,retainedWeb:model.originalWebsiteWeb' in s,
'one diagnostics owner, retry preserved':'Section("Diagnostics")' not in workspace and 'Retry this source' in workspace and 'Button("Profiles"' in header and 'Button("Source controls"' in s,
'typed query exact page before geometry': 'if media, let field = labelling, field.isText, let candidate = inspectedCandidate' in confirm and confirm.index('await saveLabel(field,path:candidate.selector') < confirm.index('let live = await boxes('),
'typed pairing uses post binding': 'Match thumbnail and video by text' in s and 'beginPick(true,field:.binding)' in s,
'photo timer honors identity, pause, active lifecycle and preferences': '4_000_000_000' in s and 'self.ownsTapeSelection(receipt)' in s and 'self.pausedID != id' in s and 'photoAdvanceEnabled' in s and 'photoAdvanceTask?.cancel()' in s,
'photo timer starts at ready image': 'if current.isImage {\n                armPhotoAdvance()\n                do' in s,
'video completion route retained': 'func loop(_ id: String, player: AVPlayer)' in s and 'prefs.bool(forKey:"pricovery.advance"), selected == id' in s,
'multiple directions carried through selection, review and lesson':s.count('FeedDirectionChoices(choices:')>=3 and 'additionalDirections:additionalDirections' in s and 'plan.setMovements([batch.direction] + more)' in s and 'report.additionalDirections = seed.additionalDirections' in s,
}
for name,p in checks.items():print(('PASS ' if p else 'FAIL ')+name)
print(f'{sum(checks.values())}/{len(checks)} B22 contracts')
if not all(checks.values()):sys.exit(1)
direction=s.split('private enum FeedDirection: String, Codable, CaseIterable {',1)[1].split('private struct ManualPairEvidence',1)[0]
methods=s.split('private struct FeedContinuation: Codable, Equatable {',1)[1].split('var route = ""',1)[0]
src='import Foundation\nenum FeedDirection: String, Codable, CaseIterable {'+direction+'\nstruct TestPlan: Codable, Equatable {'+methods+'}\n'+'''
var p=TestPlan()
precondition(p.movements == [.auto])
p.setMovements([.down,.left,.next,.down,.auto])
precondition(p.movements == [.down,.left,.next])
let round=try JSONDecoder().decode(TestPlan.self,from:JSONEncoder().encode(p))
precondition(round.movements==p.movements)
p.setMovements([.auto])
precondition(p.movements==[.auto] && p.additionalDirections==[])
p.setMovements([.right,.links])
precondition(p.movements==[.right,.links])
let old=try JSONDecoder().decode(TestPlan.self,from:Data("{\\"direction\\":\\"up\\"}".utf8))
precondition(old.movements==[.up] && old.additionalDirections==nil)
print("6/6 exact movement policy checks")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'movement.swift';p.write_text(src)
 subprocess.run(['swift',str(p)],check=True)
