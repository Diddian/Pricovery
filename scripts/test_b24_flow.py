"""B24 connection contracts. DOM and Swift inventory assertions live in their existing executable suites."""
import pathlib,sys
source=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
def section(start,end):
    return source.split(start,1)[1].split(end,1)[0] if start in source else ''
initial=section('private func scanListing(', 'private func startTaughtArrival(')
arrival=section('private func runTaughtArrival(', 'private func playableCandidate(')
refill=section('private func scheduleRefill(', 'private func finishMissingShadowRefill(')
saved=section('private func scanSavedFeed(', 'func acceptFeedResults(')
scheduler=section('private func refillListings()', 'private func queueTailRefill(')
parking=section('private func releaseShadow(', 'private func parkShadow(')
desc=section('private func descriptionContent(', 'private var pager:')
pair=section('func correctSnapshotPair(', 'fileprivate func isTeachingExcluded(')
checks={
 'initial scan matches requested batch budget':'batchLimit:goal' in initial,
 'taught arrival matches remaining intake budget':'batchLimit:remaining' in arrival,
 'refill uses full source-local goal':'batchLimit:goal' in refill,
 'force fetch continues beyond temporary empty batch':'batchLimit:goal' in saved and 'if next.isEmpty' not in saved,
 'explore allows regular eligible cursor continuation':'!exploreBrowsing && refills[url]' not in scheduler and 'needsRefill(url)' in scheduler,
 'direct video retains needed continuation':'where !needsCursorContinuation(owner)' in parking,
 'inline description natural height':'ViewThatFits(in:.vertical)' in desc and 'chevron.up' not in desc and 'Text(expanded ? "Collapse description"' not in desc,
 'pair success opens verification source after dismissal':'pendingPairVerification = (snapshot.entry,profileID,generation)' in pair and source.count('model.openPendingPairVerification()') == 2,
 'thumbnail preview must not invent a video frame':'feedModel.thumbnail(photo,allowVideoFrame:false)' in source and 'Thumbnail not fetched' in source,
 'new verification mode uses real source and current scanner':'openBrowser(next.owner,openOriginal:true,verifyLesson:true)' in source and 'verifyCorrection:model.verifyOpenedLesson' in source,
}
for name,passed in checks.items():print(('PASS ' if passed else 'FAIL ')+name)
print(f"{sum(checks.values())}/{len(checks)} B24 workflow connections");sys.exit(not all(checks.values()))
