"""Run the production Swift destination policy without a simulator."""
from pathlib import Path
import tempfile
import subprocess

source = Path("Palladium/Views/ContentView.swift").read_text()
start = source.index("private enum PlaybackPolicy")
end = source.index("private struct PricoveryClip:", start)
profiles = source[source.index("struct PricoverySource:"):source.index("@MainActor\nprivate enum PricoverySessions")]
checks = """
precondition(PlaybackPolicy.scrubTime(x: 103, width: 200, duration: 60) == 31)
precondition(PlaybackPolicy.scrubTime(x: -3, width: 100, duration: 12) == 0)
precondition(PlaybackPolicy.scrubTime(x: 200, width: 100, duration: 12)! < 12)
precondition(PlaybackPolicy.scrubTime(x: 100, width: 0, duration: 12) == nil)
precondition(PlaybackPolicy.scrubTime(x: 30, width: 300, duration: .infinity) == nil)
precondition(PlaybackPolicy.depth(position: 1, ranges: [(4,7),(0,4),(9,20)]) == 6)
precondition(PlaybackPolicy.depth(position: 0, ranges: [(1,8)]) == 0)
precondition(!PlaybackPolicy.buffered(4.99, remaining: 25))
precondition(PlaybackPolicy.buffered(2, remaining: 2))
precondition(PlaybackPolicy.buffered(5, remaining: .infinity))
precondition(Array(PlaybackPolicy.upcoming(index: 0, count: 10)) == [1,2,3,4])
precondition(Array(PlaybackPolicy.upcoming(index: 3, count: 6)) == [4,5])
precondition(PlaybackPolicy.upcoming(index: 2, count: 3).isEmpty)
precondition(PlaybackPolicy.bufferSeconds == 5)
precondition(!PlaybackPolicy.shouldPromote(watched: 2.49))
precondition(PlaybackPolicy.shouldPromote(watched: 2.5))
precondition(PlaybackPolicy.sustainedBufferSeconds == 30)
precondition(PlaybackPolicy.watchCredit(elapsed: 0.1, mediaDelta: 0.1, rate: 1, playing: false) == 0)
precondition(PlaybackPolicy.watchCredit(elapsed: 0.1, mediaDelta: 0, rate: 1, playing: true) == 0)
precondition(PlaybackPolicy.watchCredit(elapsed: 0.1, mediaDelta: 0.1, rate: 1, playing: true) == 0.1)
precondition(PlaybackPolicy.watchCredit(elapsed: 4.8, mediaDelta: 4.7, rate: 1, playing: true) == 4.7)
precondition(PlaybackPolicy.watchCredit(elapsed: 4.8, mediaDelta: 1, rate: 1, playing: true) == 1)
precondition(PlaybackPolicy.watchCredit(elapsed: 0.2, mediaDelta: 12, rate: 1, playing: true) == 0)
precondition(PlaybackPolicy.watchCredit(elapsed: 1.5, mediaDelta: 3, rate: 2, playing: true) == 1.5)
precondition(PlaybackPolicy.watchCredit(elapsed: 0.2, mediaDelta: -4, rate: 1, playing: true) == 0)
print("Verified 2.5-second sustained playback threshold and paused/stalled exclusions.")
precondition(PlaybackPolicy.edge(x: 24, width: 390))
precondition(PlaybackPolicy.edge(x: 360, width: 390))
precondition(!PlaybackPolicy.edge(x: 200, width: 390))
print("Verified four-item lookahead, feed boundaries, five-second buffer target and both hold zones.")
for (host, path) in [("youtube.com", "/shorts"), ("www.instagram.com", "/reels"), ("facebook.com", "/reel"), ("www.tiktok.com", "/foryou"), ("snapchat.com", "/spotlight")] {
    let choice = ShortDestination.match(URL(string: "https://" + host + "/")!)
    precondition(URL(string: choice!.address)!.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")) == String(path.dropFirst()))
}
for url in ["https://youtube.com/watch?v=abc", "https://youtube.com.example.org/", "https://www.instagram.com/reel/123/", "https://youtube.com/?v=abc", "https://example.org"] {
    precondition(ShortDestination.match(URL(string: url)!) == nil)
}
print("Verified 5 short feeds and 5 direct link / host exclusions.")
let mobile = URL(string: "https://m.Youtube.Com/shorts")!
let swiped = URL(string: "https://m.youtube.com/shorts/abcdefgh123?token=redacted")!
precondition(PricoveryProfilePolicy.feedEntry(start: mobile, current: swiped)?.absoluteString == "https://m.youtube.com/shorts")
let canonicalWatch = PricoveryProfilePolicy.shortWatchPage(swiped)!
precondition(canonicalWatch.absoluteString == "https://m.youtube.com/watch?v=abcdefgh123")
precondition(PricoveryProfilePolicy.youtubeID(canonicalWatch.absoluteString) == PricoveryProfilePolicy.youtubeID(swiped.absoluteString))
for raw in ["https://m.youtube.com/shorts", "https://m.youtube.com:411/shorts/abcdefgh123",
            "https://example.test/shorts/abcdefgh123", "https://m.youtube.com/shorts/short",
            "https://user@m.youtube.com/shorts/abcdefgh123"] {
    precondition(PricoveryProfilePolicy.shortWatchPage(URL(string:raw)!) == nil)
}
print("Verified exact same-origin Shorts watch fallback, stripped query tokens, and invalid exclusions.")
let playlist = URL(string: "https://Example.test/playlist?list=ABC&token=redacted")!
let child = URL(string: "https://example.test/video/42")!
precondition(PricoveryProfilePolicy.feedEntry(start: playlist, current: child)?.absoluteString == "https://example.test/playlist?list=ABC")
print("Verified canonical Shorts and saved playlist entry URLs.")
"""
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "routes.swift"
    script.write_text("import Foundation\n" + profiles + source[start:end] + checks)
    subprocess.run(["swift", str(script)], check=True)

# Exercise the exact production routing against synthetic resolver responses.
assert 'Open this Short on YouTube' not in source
assert 'await prepareYouTube(clip,post:youtube,active:active)' in source
assert 'await model.playYouTube(page,' in source
resolver = "func playYouTube(" + source.split("func playYouTube(", 1)[1].split("    func previewPost(", 1)[0]
fixture = r"""
struct PricoveryClip {
    let url: String
    let title: String
    let thumbnail: String?
    let accountSource: String
    let linkedVideo: Bool
    let postLink: String
    func allowsPlayback(_ url: URL) -> Bool { true }
}
struct Response {
    var error: String? = nil
    var candidates: [URL] = []
    var formatCount: Int? = nil
    var videoOnlyStreams: [String]? = nil
}
enum Diagnostics { static func note(_ name: String, _ value: Int) {} }
@MainActor final class Model {
    let profileID = UUID()
    static func webURL(_ address: String) -> URL? { URL(string:address) }
    var responses: [Response] = []
    var requested: [PricoveryClip] = []
    var sessions: [Bool?] = []
    func excluded(_ url: URL) -> Bool { false }
    func resolve(_ clip: PricoveryClip, session: Bool?) async -> Response? {
        requested.append(clip)
        sessions.append(session)
        return responses.isEmpty ? nil : responses.removeFirst()
    }
    func nativeStreamURLs(_ result: Response, clip: PricoveryClip, excluding page: URL) -> [URL] {
        result.candidates
    }
    PRODUCTION
}
@MainActor func testRoute() async {
    let short = URL(string:"https://m.youtube.com/shorts/abcdefgh123")!
    let watch = URL(string:"https://m.youtube.com/watch?v=abcdefgh123")!
    let owner = URL(string:"https://m.youtube.com/shorts")!
    let a = URL(string:"https://example.test/a.mp4")!
    let b = URL(string:"https://example.test/b.mp4")!
    precondition(PricoveryProfilePolicy.youtubePlaybackPost(short.absoluteString + "?si=secret") == short)
    precondition(PricoveryProfilePolicy.youtubePlaybackPost(a.absoluteString,attributedPost:short.absoluteString) == short)
    precondition(PricoveryProfilePolicy.youtubePlaybackPost(short.absoluteString,
        attributedPost:"https://m.youtube.com/watch?v=abcdefgh124") == nil)
    precondition(PricoveryProfilePolicy.youtubePlaybackPost(watch.absoluteString + "&v=abcdefgh124") == nil)
    let model = Model()
    var attempted: [URL] = []
    model.responses = [.init(candidates:[a]),.init(candidates:[a,b])]
    let recovered = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ true }) { url in
        attempted.append(url)
        return url == b
    }
    precondition(recovered && attempted == [a,b])
    precondition(model.requested.map(\.url) == [short.absoluteString,watch.absoluteString])
    precondition(model.requested.allSatisfy { $0.postLink == short.absoluteString && $0.accountSource == owner.absoluteString })
    model.requested = []
    model.responses = [.init(error:"Could not verify the selected YouTube video."),.init(candidates:[b])]
    let refused = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ true }) { _ in
        preconditionFailure("An identity error must never attempt a stream")
    }
    precondition(!refused && model.requested.count == 1)
    model.requested = []
    model.responses = [.init(error:"No compatible stream."),.init(candidates:[b])]
    let alternate = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ true }) { $0 == b }
    precondition(alternate && model.requested.count == 2)
    model.requested = []
    model.responses = [.init(error:"No compatible stream.",videoOnlyStreams:[a.absoluteString]),.init(candidates:[b])]
    attempted = []
    let audioPreferred = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ true }) { url in
        attempted.append(url)
        return true
    }
    precondition(audioPreferred && attempted == [b])
    model.requested = []
    model.responses = [.init(error:"No compatible stream.",videoOnlyStreams:[a.absoluteString]),.init(error:"No compatible stream."),.init(error:"No compatible stream.")]
    let silentFallback = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ true }) { $0 == a }
    precondition(silentFallback && model.requested.count == 3)
    model.requested = []
    model.sessions = []
    model.responses = [.init(error:"No compatible stream."),.init(error:"No compatible stream."),.init(candidates:[b])]
    let desktop = await model.playYouTube(short,owner:owner,profile:model.profileID,session:true,isCurrent:{ true }) { $0 == b }
    precondition(desktop && model.requested.last?.url == "https://www.youtube.com/watch?v=abcdefgh123")
    precondition(model.sessions == [true,true,false])
    model.requested = []
    model.responses = [.init(candidates:[a]),.init(candidates:[b])]
    var current = true
    let cancelled = await model.playYouTube(short,owner:owner,profile:model.profileID,isCurrent:{ current }) { _ in
        current = false
        return false
    }
    precondition(!cancelled && model.requested.count == 1)
    print("Verified exact native YouTube route, retry order, identity failure and stale selection.")
}
await testRoute()
"""
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "youtube-native.swift"
    script.write_text("import Foundation\n" + profiles + fixture.replace("PRODUCTION", resolver))
    subprocess.run(["swift", str(script)], check=True)

# Benchmark isolated production code with optimizations. No live network needed.
with tempfile.TemporaryDirectory() as temp:
    root = Path(temp)
    script = root / "main.swift"
    executable = root / "rank"
    clips = source[source.index("private enum PricoveryDisplayMetadata"):source.index("private struct PricoveryImagePayload")]
    evidence = source[source.index("private struct FeedCardEvidence:"):source.index("private struct FeedCardRule:")]
    bench = Path("scripts/feed_test/RankingBenchmark.swift").read_text()
    script.write_text("import Foundation\n" + profiles + evidence + clips + bench)
    subprocess.run(["swiftc", "-O", str(script), "-o", str(executable)], check=True)
    subprocess.run([str(executable)], check=True)
