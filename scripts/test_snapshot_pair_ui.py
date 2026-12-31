"""Static integration guards only; native UI test is scripts/feed_test/ui16/run.py."""
from pathlib import Path
import sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
def section(a,b):return s.split(a,1)[1].split(b,1)[0] if a in s and b in s.split(a,1)[1] else ''
picker=section('private struct SnapshotPairPicker:','private enum ReviewedFeedPurpose')
teach=section('private struct PricoveryFeedReview:','private struct PricoveryBrowserView:')
corr=section('func pairFromFeed(','fileprivate func isTeachingExcluded')
activate=section('func activate(_ id:','private func prepareImage')
checks={
 'two stage Teach and confirm': 'Button("Pair thumbnail") { openPairStage() }' in teach and '.sheet(item:$stage,onDismiss:' in teach and 'save(.teach,pairs:pairs)' in teach,
 'reuse current fetched snapshot': 'report.samples.filter' in teach and 'PairSnapshot.make' in teach and 'model.downloadURL' in teach,
 'same picker for corrections': s.count('SnapshotPairPicker(snapshot:snapshot,')==3 and 'func correctSnapshotPairs' in corr,
 'correction does not browse or fetch listing': 'pages.filter { $0.accountSource == owner' in corr and not any(x in corr for x in ['openBrowser(', 'web.load(', 'discover(', 'refresh(']) and 'verifiedURL:pair.actual' in corr,
 'batch keeps selected slots and validates every pair before writing': 'for pair in pairs' in corr and corr.index('for pair in pairs') < corr.index('SitePrivacy.writeLesson') < corr.index('replaceMedia(at:index') and 'targetIDs.insert(old.id).inserted' in corr and 'model.correctSnapshotPairs(snapshot,pairs)' in s,
 'review is a single explicit browser entry': 'Button("Confirm Teaching"' in s and 'Review Teaching' in s and 'Section("Thumbnail pairs")' in s and 'Button("Apply Lesson to Source")' in s,
 'repeat and undo': 'pairs.append(' in picker and 'ForEach(pairs)' in picker and 'Button("Undo"' in picker,
 'validated direct or known-post playback with no visible browser': 'preview.sample(target,post:candidate.actual == nil' in picker and 'preview.sample(post,post:true' in picker and 'result == .video' in picker and 'FeedPairPolicy.match' in picker and 'openBrowser(' not in picker,
 'safe no-pair existing lesson': 'allowWithoutPairs:!report.freshTest && canSave && pairPoster == nil' in teach and 'pairs.isEmpty && (snapshot.isCorrection || !snapshot.allowWithoutPairs)' in picker,
 'persist exact correction; activate reusable relationship only after distinct evidence': 'recordManualPairs(pairs,entry:snapshot.entry)' in corr and 'recordVerifiedThumbnailGroup(post:post,group:group)' in s and 'proposal.subjects.count >= 2' in s and 'Verify more examples from Source Control.' in corr,
 'preview is not a staged pair': 'pendingPair = .init(' in picker and 'pairs.append(' not in section('private func choose(_ candidate: SnapshotVideo)','private func photoKey(') and 'pairs.append(pair)' in section('private func addPair()','private func selectPhoto('),
 'actual image and video proof precede Add': 'readyPhotos.contains(photoKey(pair.poster))' in picker and 'preview.player.currentItem?.status == .readyToPlay' in picker and '(preview.player.currentItem?.asset as? AVURLAsset)?.url == pair.actual' in picker and 'result == .video' in picker,
 'final commit cannot skip pending pair or invalid source': 'guard validPairs, pendingPair == nil else { return }' in picker and 'pendingPair != nil || !validPairs' in picker and 'snapshot.profile == model.profileID' in section('private var validPairs: Bool','private func tile('),
 'retry retains only explicit additions in the same session': 'preserveDraft(); request = UUID(); preview.reset(); findMore()' in picker and 'draft?.retain(pairs,entry:snapshot.entry,profile:snapshot.profile,seed:snapshot.seed)' in picker and 'seedKey == Self.key(seed)' in s and 'copy.verifiedPlayer = nil' in s,
 'review reopens retained pair choices and respects exclusions': 'rows:rows + pairRows' in teach and 'excludedIDs.contains($0.poster.id)' in teach and 'excludedIDs.contains($0.video.id)' in teach and s.count('pairDraft:pairingDraft')==2,
 'preview cancellation preserves existing pairs and invalidates request': 'request = UUID(); preview.reset(); pendingPair = nil; video = nil; busy = false' in picker and 'Button("Cancel preview")' in picker,
 'all confirmed examples excluded from feed': 'for pair in batch.confirmedPairs' in s,
 'deferred media teardown, generation scoped': '500_000_000' in activate and 'self.generation == stamp' in activate and 'self.pruneFiles(keeping:retain)' in activate,
 'warm transition preserves old player pause': 'stop(preservingPump: preservingPump || alreadyPrepared)' in activate and 'index - 1' in activate and 'if key == activeID || !enabled { player.pause()' in s,
}
for name,ok in checks.items():print(('PASS ' if ok else 'FAIL ')+name)
sys.exit(not all(checks.values()))
