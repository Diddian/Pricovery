"""Reproduce the B28 native proof, refresh, preview and status failures on host Swift."""
from pathlib import Path
import subprocess
import sys
import tempfile

source = Path(sys.argv[1] if len(sys.argv)>1 else "Palladium/Views/ContentView.swift").read_text()


def section(start, end):
    first = source.index(start)
    return source[first:source.index(end, first + len(start))]


def run(code):
    with tempfile.TemporaryDirectory() as temp:
        script = Path(temp) / "probe.swift"
        script.write_text("import Foundation\n" + code)
        subprocess.run(["swift", str(script)], check=True)


proof = section("private struct PricoveryContinuationEvidence", "private struct PricoveryFrameEvidence")
if "testedAssets:evidence.assets" not in source:
    raise SystemExit("FAIL B28 drops native proof assets before the shared five-asset gate")
assert "batch.testedAssets.count>=5" in section("fileprivate func commitVerifiedTeaching", "static func matchesPreview")
run(proof + r"""
private var evidence = PricoveryContinuationEvidence()
for n in 1...4 {
    precondition(evidence.record(["post-\(n)"],asset:"asset-\(n)",round:(n+1)/2))
}
precondition(!evidence.ready)
precondition(!evidence.record(["wrong-post"],asset:"asset-1",round:3))
precondition(evidence.record(["post-5"],asset:"asset-5",round:3))
precondition(evidence.ready && evidence.rounds == 3 && evidence.assets.count == 5)
let reviewed: Set<String> = ["asset-1","asset-2","asset-3"]
precondition(evidence.assets.union(reviewed).count == 5)
evidence.exclude(["post-5"])
precondition(!evidence.ready && evidence.assets.count == 4)
print("PASS native proof delivers five exact assets across three rounds")
""")

refresh = section("    func refresh(busy: Bool", "    private static let feedIDKeys")
hold = refresh[refresh.index("        if manual {"):refresh.index("        for owner in urls")]
assert "resetFeed()" not in hold.split("        } else {")[0]
assert ".refreshable { await model.refreshFromTop(busy:engineBusy) }" in source
receipt = section("private struct FeedRefreshReceipt:", "// A playable trial")
run(receipt + r"""
private struct Clip { let id:String }
private final class Fixture {
    var generation = UUID()
    var pages = [Clip(id:"a"),Clip(id:"b"),Clip(id:"c"),Clip(id:"d")]
    var selected = "b", query = "motion", anchor = "c"
    var refreshExistingIDs = Set<String>()
    var refreshState:FeedRefreshReceipt?
    var discoveryTask:Task<Void,Never>?,preloadTask:Task<Void,Never>?,pressureTask:Task<Void,Never>?
    var validating=false,loading=false
    var lastExploreRefillAnchor:String?
    var failedResources = Set<String>()
    func cancelAlternate() {}
    func endCursors() {}
    func resetFeed() { pages=[];selected="";query="";anchor="" }
    func beginRefresh(manual:Bool) {
        BEGIN
    }
}
private let fixture = Fixture()
fixture.beginRefresh(manual:true)
let token = fixture.generation
precondition(fixture.pages.map(\.id) == ["a","b","c","d"])
precondition(fixture.selected == "b" && fixture.query == "motion" && fixture.anchor == "c")
precondition(fixture.refreshExistingIDs == Set(["a","b","c","d"]))
private var offline = fixture.refreshState!
offline.update(generation:token,active:true,engineBusy:false,scanning:false,validating:false,terminal:"Offline. Retry.",blocked:true)
precondition(offline.phase == .blocked && fixture.pages.map(\.id) == ["a","b","c","d"])
private var success = fixture.refreshState!
precondition(!success.accept(generation:token,isHeld:true,isWarm:false))
precondition(success.accept(generation:token,isHeld:false,isWarm:false))
print("PASS offline refresh keeps ordered inventory and anchors and rejects an old ready item as fresh")
""".replace("BEGIN", hold).replace("var failedResources = Set<String>()","var failedResources = Resources()").replace("private struct Clip", "private struct Resources { mutating func clear() {} }\nprivate struct Clip"))

activity = section("private struct FeedRefillWindow:", "private enum FeedDirection:")
run(activity + r"""
private var activity = SourceActivity(number:1)
activity.record(.queued,1)
let queued = activity.status
activity.record(.playable,1)
precondition(queued != activity.status)
precondition(SavedSourceProgress.select(gated:false,verified:false,pending:true,canContinue:false,exhausted:false,taught:true) == .validating)
precondition(SavedSourceProgress.select(gated:false,verified:false,pending:false,canContinue:false,exhausted:false,taught:true) == .lessonNeedsRetry)
precondition(SavedSourceProgress.select(gated:false,verified:false,pending:false,canContinue:false,exhausted:true,taught:true) == .exhausted)
print("PASS queued, verified, lesson retry and genuine exhaustion are distinct")
""")

intake = section("    private func previewSource(_ url:", "    private func sourceRow")
assert "teach = url" in intake and "addSource(" not in intake
assert "model.addSource(" not in section("    private func submitSource()", "    private func playbackGlass")
assert 'accessibilityLabel("Find websites")' in source
print("PASS URL and provider previews have no registry write; Explore separates loaded search and websites")

substitution = section("    private var freshIdentity:", "    private var controls:")
assert "guard !usePost, canSave" in substitution
assert "freshMatches[row.id] = nil" in section("Button(ignored.contains(row.id)", "FeedDirectionChoices(choices:movements)")
live_trial = section("    private func previewCurrentTrial()", "    private var browserContent")
assert "readTeachingCheck(page,entry:entry)" in live_trial and "PricoveryTeachingMetadata.matches(previous,clip,entry:entry)" in live_trial
assert "LiveTeachingCheck.self" in section("private func readTeachingCheck(", "private func readyTeachingPage(")
print("PASS alternate preview cannot confirm its cover; current-post trial rereads media on an unchanged URL")

# Playlist preflight must use the existing shared interpreter lock, not the removed legacy helper.
preflight = section("    fileprivate func preflightCandidates(", "    private func fetch(")
assert "await acquireFeedPython()" in preflight and "defer { Self.pythonBusy = false }" in preflight
assert "Self.acquirePython()" not in source
print("PASS playlist preview uses the same shared Python ownership gate and releases it")
