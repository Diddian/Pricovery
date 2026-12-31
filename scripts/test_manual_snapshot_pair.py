"""Static source guards, not native UI acceptance."""
from pathlib import Path
import sys
s=Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
def section(a,b):return s.split(a,1)[1].split(b,1)[0] if a in s and b in s.split(a,1)[1] else ''
choose=section('private struct SnapshotPairPicker:','private extension FeedContinuation')
tile=section('private struct SnapshotMediaTile:','private struct SnapshotPairPicker:')
corr=section('func pairFromFeed(','fileprivate func isTeachingExcluded')
more=section('private func more(_ clip:','private func overlay(')
checks={
 'Pair action always accessible from current More': 'Button("This is a thumbnail"' in more and 'if clip.isImage && clip.gallery == nil' not in more,
 'current misclassified image or attached thumbnail can seed picker': 'images[clip.id] != nil || imageAddress' in corr and 'else if let cover = clip.thumbnail' in corr and 'correctionID:clip.id' in corr,
 'manual A/B confirmation can differ in URL/post': 'snapshot.contains(poster,candidate)' in choose and 'These items do not identify the same post.' not in choose and 'group:match?.1' in choose and 'result == .video' in choose,
 'bounded direct first-frame and fallback': 'snapshotURL:actual' in tile and 'Photo preview ready' in tile and 'Still preview, tap to play' in tile and 'Retry preview' in tile and 'frameRequests >= limit' in s and 'AVAssetImageGenerator(asset:asset)' in s,
 'manual evidence persists structural route not raw URL': 'ManualPairEvidence: Codable' in s and 'recordManualPairs(pairs,entry:snapshot.entry)' in corr and 'posterRoute' in s and 'videoRoute' in s and 'manualPairEvidence' in s,
 'manual method storage exact source/profile, not shared layout': 'scopedPairMethodKey' in s and 'profile.uuidString + "." + PricoveryBookmarks.fingerprint(entry.absoluteString)' in s and 'prefs.set(bytes,forKey:sourceKey)' in s and 'result.continuation?.clearPrivateMediaEvidence()' in s and 'exactMediaPairs' in s and 'suppressedPoster(candidate)' in s,
 'conservative auto only independent evidenced matching posts': 'recordManualPairs(pairs,entry:snapshot.entry)' in corr and 'recordVerifiedThumbnailGroup(post:post,group:group)' in s and 'proposal.subjects.count >= 2' in s and 'plan.explicitThumbnailPair == true' in corr and 'manualOnly' in s,
 'same snapshot source/profile and no reload': 'profileID == snapshot.profile' in corr and 'pair.video.accountSource == source' in corr and 'snapshot.contains(pair.poster' in corr and not any(x in corr for x in ['openBrowser(', 'web.load(', 'discover(', 'refresh(']) and 'verifiedURL:pair.actual' in corr,
 'lazy rows and bounded preview': 'LazyVStack' in choose and '.task(id:attempt)' in tile and '!Task.isCancelled' in tile,
}
for name,ok in checks.items():print(('PASS ' if ok else 'FAIL ')+name)
sys.exit(not all(checks.values()))
