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
