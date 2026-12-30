"""Static integration guards only; native UI test is scripts/feed_test/ui16/run.py."""
from pathlib import Path
import sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
def section(a,b):return s.split(a,1)[1].split(b,1)[0] if a in s and b in s.split(a,1)[1] else ''
picker=section('private struct SnapshotPairPicker:','private enum ReviewedFeedPurpose')
teach=section('private struct PricoveryFeedReview:','private struct PricoveryBrowserView:')
corr=section('func pairFromFeed(','func openBrowser(')
activate=section('func activate(_ id:','private func prepareImage')
checks={
 'two stage Teach and confirm': 'Button("Pair thumbnail") { openPairStage() }' in teach and '.sheet(item:$stage,onDismiss:' in teach and 'save(.teach,pairs:pairs)' in teach,
 'reuse current fetched snapshot': 'report.samples.filter' in teach and 'PairSnapshot.make' in teach and 'model.downloadURL' in teach,
 'same picker for corrections': s.count('SnapshotPairPicker(snapshot:snapshot,findMore:')==2 and 'func correctSnapshotPair' in corr,
 'correction does not browse or fetch listing': 'pages.filter { $0.accountSource == owner }' in corr and not any(x in corr for x in ['openBrowser(', 'web.load(', 'discover(', 'refresh(']) and 'verifiedURL:pair.actual' in corr,
 'repeat and undo': 'pairs.append(' in picker and 'ForEach(pairs)' in picker and 'Button("Undo"' in picker,
 'validated direct or known-post playback with no visible browser': 'preview.sample(target,post:candidate.actual == nil' in picker and 'preview.sample(post,post:true' in picker and 'result == .video' in picker and 'FeedPairPolicy.match' in picker and 'openBrowser(' not in picker,
 'safe no-pair existing lesson': 'allowWithoutPairs:canSave' in teach and 'pairs.isEmpty && (snapshot.isCorrection || !snapshot.allowWithoutPairs)' in picker,
 'persist only evidenced relationship': 'if let (post,group) = verified' in corr and 'plan.explicitThumbnailPair = true' in corr and 'label the thumbnail and full video in the same card' in corr,
 'all confirmed examples excluded from feed': 'for pair in batch.confirmedPairs' in s,
 'deferred media teardown, generation scoped': '500_000_000' in activate and 'self.generation == stamp' in activate and 'self.pruneFiles(keeping:retain)' in activate,
 'warm transition preserves old player pause': 'stop(preservingPump: preservingPump || alreadyPrepared)' in activate and 'index - 1' in activate and 'if key == activeID || !enabled { player.pause()' in s,
}
for name,ok in checks.items():print(('PASS ' if ok else 'FAIL ')+name)
sys.exit(not all(checks.values()))
