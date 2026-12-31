"""Run acquisition ownership against the production Swift policy on a host."""
import os
from pathlib import Path
import subprocess
import tempfile

source = Path(os.environ.get("PRICOVERY_SOURCE", "Palladium/Views/ContentView.swift")).read_text()
profiles = source[source.index("struct PricoverySource:"):source.index("private enum PricoveryListPolicy")]
catalog = source[source.index("private struct ShortDestination:"):source.index("// Display-only labels.")]
checks = r'''
func url(_ value: String) -> URL { URL(string: value)! }
let routes = [
    ("https://www.youtube.com/shorts/", "https://www.youtube.com/shorts/LabShort001"),
    ("https://www.tiktok.com/foryou", "https://www.tiktok.com/@lab/video/123"),
    ("https://www.instagram.com/reels/", "https://www.instagram.com/reel/123/"),
    ("https://www.facebook.com/reel/", "https://www.facebook.com/reel/123/"),
    ("https://www.snapchat.com/spotlight", "https://www.snapchat.com/@lab/spotlight/123"),
    ("https://www.likee.video/en/trending", "https://www.likee.video/@lab/video/123"),
    ("https://www.kwai.com/discover/trendingvideo", "https://www.kwai.com/@lab/video/123"),
    ("https://rumble.com/", "https://rumble.com/v123-field-study.html"),
    ("https://loops.video/", "https://loops.video/v/123"),
    ("https://peertube.tv/videos/overview", "https://peertube.tv/w/123"),
]
var failures = 0
func check(_ value: Bool, _ label: String) {
    if !value { failures += 1 }
    print((value ? "PASS " : "FAIL ") + label)
}
for (listing, post) in routes {
    let source = url(listing), item = url(post)
    check(PricoveryProfilePolicy.feedEntry(start:source,current:item) == source, "preserve " + listing)
    check(PricoveryProfilePolicy.feedEntry(start:source,current:item,parent:source) == source, "verified parent " + listing)
    check(PricoveryProfilePolicy.feedEntry(start:item,current:item) == item, "standalone " + item.host!)
}
let entry = url("https://example.test/section")
let clip = url("https://example.test/view/abc")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:clip,parent:entry) == entry, "unknown listing with explicit parent")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:clip) == clip, "unknown listing without evidence")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:clip,parent:url("https://example.test/login")) == clip, "reject login as owner")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:clip,parent:url("https://other.test/section")) == clip, "reject cross-origin parent")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:clip,parent:url("https://example.test/clip.mp4")) == clip, "reject asset as owner")
check(PricoveryProfilePolicy.feedEntry(start:entry,current:url("https://example.test/video.mp4?token=fixture-token")) == nil, "direct asset cannot become a listing")
check(PricoveryProfilePolicy.feedEntry(start:url("https://example.test/playlist?list=ABC"),current:clip)?.query == "list=ABC", "playlist preserved")
let tiktok = url("https://www.tiktok.com/foryou")
check(PricoveryProfilePolicy.feedEntry(start:tiktok,current:url("https://www.tiktok.com/discover"))?.path == "/discover", "honor deliberate section navigation")
let second = url("https://www.tiktok.com/@lab/video/124")
check(PricoveryProfilePolicy.feedEntry(start:url(routes[1].1),current:second,parent:url(routes[1].1)) == second, "individual post cannot become sibling listing")
check(PricoveryProfilePolicy.threadsPost(url("https://www.threads.com/@lab/post/AbCd123?x=1"))?.query == nil, "canonical Threads post")
for (listing, _) in routes where !listing.contains("rumble") {
    let feed = url(listing)
    let home = url("https://" + feed.host! + "/")
    check(ShortDestination.match(home)?.address == listing, "homepage destination " + feed.host!)
}
check(ShortDestination.match(url("https://www.tiktok.com.evil.example/")) == nil, "exclude lookalike provider")
check(ShortDestination.match(url("https://www.tiktok.com/@lab/video/123")) == nil, "exclude exact post from homepage suggestions")
exit(failures == 0 ? 0 : 1)
'''
if "private enum SavedSourceProgress:" in source:
    state = source[source.index("private enum SavedSourceProgress:"):source.index("private enum FeedEvent:")]
    checks = checks.replace("exit(failures == 0 ? 0 : 1)", r'''
private func status(_ gate: Bool = false, _ validated: Bool = false, _ queued: Bool = false,
            _ canContinue: Bool = false, _ exhausted: Bool = false, _ taught: Bool = false) -> SavedSourceProgress {
    SavedSourceProgress.select(gated:gate,verified:validated,pending:queued,canContinue:canContinue,
                               exhausted:exhausted,taught:taught)
}
check(status(false,false,true) == .validating, "queued is awaiting validation")
check(status(true,true,true,true,true,true) == .access, "site gate remains explicit")
check(status(false,true,true) == .ready, "actual validation permits ready")
check(status(false,false,false,true) == .continuing, "unseen loading can continue")
check(status(false,false,false,false,true) == .exhausted, "confirmed exhaustion is explicit")
check(status(false,false,false,false,false,true) == .lessonNeedsRetry, "lesson without playable posts reports retry")
check(status() == .retry, "empty unverifiable listing reports retry")
check(PricoveryProfilePolicy.singleMediaEntry(url("https://example.test/clip.mp4")), "direct media can be previewed as an individual item")
check(PricoveryProfilePolicy.singleMediaEntry(url("https://example.test/watch?v=12")), "exact query post is an individual item")
check(!PricoveryProfilePolicy.singleMediaEntry(url("https://example.test/watch?v=")), "empty query listing can be added")
check(!PricoveryProfilePolicy.singleMediaEntry(url("https://youtube.com/watch?v=abcdefgh123&list=List")), "playlist context can be added")
exit(failures == 0 ? 0 : 1)
''')
else:
    state = ""
order_fixture = ""
if "func moveSources(_ indices: IndexSet, to target: Int) -> Bool" in source:
    move = source[source.index("    func moveSources("):source.index("    func downloadURL(")]
    store = source[source.index("    private func persistProfiles("):source.index("    private func saveProfiles(")]
    order_fixture = r'''
// SwiftUI supplies move on iOS. This stand-in implements its index handling,
// while order publication and UserDefaults read-back below are production Swift.
private extension Array {
    mutating func move(fromOffsets offsets: IndexSet, toOffset target: Int) {
        let moving = offsets.map { self[$0] }
        for index in offsets.reversed() { remove(at:index) }
        insert(contentsOf:moving,at:target - offsets.filter { $0 < target }.count)
    }
}
private enum Diagnostics { static func note(_ name: String) {} }
private enum SitePrivacy { static func recoverInterruptedLessonWrite() -> Bool { true } }
private final class OrderLibrary {
    var updates = 0
    func sync(_ profiles: [PricoveryProfile], current: UUID?) { updates += 1 }
}
private final class OrderModel {
    static let profileKey = "order.fixture"
    let prefs: UserDefaults
    var profiles: [PricoveryProfile]
    var profileID: UUID
    let library: OrderLibrary? = OrderLibrary()
    let chosen = true
    let replaying = false
    var profileRegistryReadable = true
    init(_ profiles: [PricoveryProfile], prefs: UserDefaults) {
        self.profiles = profiles
        self.profileID = profiles[0].id
        self.prefs = prefs
    }
    ORDER_METHOD
    STORAGE_METHOD
}
'''.replace("ORDER_METHOD", move).replace("STORAGE_METHOD", store)
    order_checks = r'''
let suite = "source-order-" + UUID().uuidString
let orderPrefs = UserDefaults(suiteName:suite)!
defer { orderPrefs.removePersistentDomain(forName:suite) }
let one = PricoverySource(url:"https://one.test/feed")
let two = PricoverySource(url:"https://two.test/feed",useSession:true,enabled:false)
private let first = PricoveryProfile(id:UUID(),name:"First",sources:[one,two])
private let other = PricoveryProfile(id:UUID(),name:"Other",sources:[one])
private let order = OrderModel([first,other],prefs:orderPrefs)
check(order.moveSources(IndexSet(integer:0),to:2), "publish a valid order change")
let durable = try JSONDecoder().decode([PricoveryProfile].self,from:orderPrefs.data(forKey:"order.fixture")!)
check(durable == order.profiles && durable[0].sources == [two,one], "durable read-back includes session, enabled state and order")
check(durable[1] == other, "source order is scoped to the current profile")
order.profileRegistryReadable = false
check(!order.moveSources(IndexSet(integer:0),to:2) && order.profiles == durable, "unwritable registry leaves published order intact")
check(order.library?.updates == 1, "failed persistence does not publish to the library")
check(!order.moveSources(IndexSet(integer:6),to:2), "out-of-range reorder is rejected")
exit(failures == 0 ? 0 : 1)
'''
    checks = checks.replace("exit(failures == 0 ? 0 : 1)", order_checks)

with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "acquisition.swift"
    script.write_text("import Foundation\n" + profiles + catalog + state + order_fixture + checks)
    subprocess.run(["swift", str(script)], check=True)
