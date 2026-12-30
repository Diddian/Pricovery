import CryptoKit
import AVFoundation
import CoreMedia
import CoreVideo
import CoreImage
import AVFAudio
import ImageIO
// Compiled in a disposable simulator app alongside the production model.
// Only extraction, diagnostic collection and cookie serialization are test doubles.
import Foundation
import UIKit
import WebKit
import SwiftUI
import Combine
import AVKit
import OSLog

@MainActor private enum Diagnostics {
    static var events: [(String, Int)] = []
    static func note(_ name: String, _ value: Int = 0) { events.append((name, value)) }
}
private enum NetscapeCookieExporter {
    static func text(from cookies: [HTTPCookie]) throws -> String { fatalError("unexpected signed-in extraction") }
}
private enum PythonFlowRunner {
    struct Gallery {
        enum Kind { case image, video }
        struct Row { let mediaType: Kind; let url, title: String; let thumbnailURL: String? }
        let items: [Row] = []
    }
    static func pricoveryRecognize(page: String, links: [String]) async -> [Int] {
        links.indices.filter { links[$0].hasPrefix("https://queue.test/odd/") }
    }
    static func pricoveryDiscover(url: String, resolve: Bool, cookieFilePath: String?, pageOffset: Int = 0, cachePath: String = "") async -> String {
        precondition(cookieFilePath == nil)
        if resolve && url == "https://resolve.test/reels/42" {
            return #"{"streams":["https://media.test/primary.m3u8","https://media.test/high.m3u8","https://media.test/video.mp4","https://media.test/preview.mp4"]}"#
        }
        return "{}"
    }
    static func resolveGallery(url: String, cookieFilePath: String?, packageSourceJSON: String, liveLogFD: Int?) async -> Gallery { Gallery() }
}
@main
struct FeedProbe: App {
    var body: some Scene { WindowGroup { ProbeScreen() } }
}

@MainActor private struct ProbeScreen: View {
    @StateObject private var model = PricoveryFeedModel()
    var body: some View {
        ZStack {
            Color.black
            if let id = model.selected, let player = model.players[id] {
                PricoveryPlayerSurface(player: player, tap: {}, hold: { _ in })
            }
        }.task { await run() }
    }
    func expect(_ label: String, seconds: Int = 10, _ check: () -> Bool) async {
        for _ in 0..<(seconds * 10) {
            if check() { print("PASS", label); return }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        let index = model.clips.firstIndex { $0.id == model.selected } ?? -1
        let running = model.players.values.filter { $0.rate > 0 }.count
        let state = "index=\(index) pages=\(model.pages.count) players=\(model.players.count) running=\(running)"
        finish("FAIL \(label) \(state) " + String(describing: Diagnostics.events.suffix(24)))
        fatalError(label)
    }
    func finish(_ result: String) {
        try! result.write(to: URL.documentsDirectory.appendingPathComponent("verdict"), atomically: true, encoding: .utf8)
    }
    func run() async {
        // Preserve the last successful step if a synchronous assertion trips.
        setbuf(stdout, nil)
        let base = "http://127.0.0.1:PROBEPORT/"
        func clip(_ path: String, _ kind: String = "directVideo") -> PricoveryClip {
            PricoveryClip(url: base + path, title: "Science", thumbnail: nil, kind: kind)
        }
        precondition(!model.chosen && model.activeProfile.sources.isEmpty)
        model.createProfile("Science")
        let first = model.profileID
        model.addSource(URL(string: base + "1.mp4")!)
        model.setDefault(true)
        precondition(PricoveryFeedModel().defaultProfile == first)
        model.createProfile("Art")
        precondition(model.activeProfile.sources.isEmpty && PricoveryFeedModel().profileID == first)
        model.selectProfile(first)
        model.setDefault(false)
        precondition(PricoveryFeedModel().chosen && PricoveryFeedModel().profileID == first)
        print("PASS blank, default persistence and profile isolation")
        model.setEnabled(true)
        let items = (1...9).map { clip(String($0) + ".mp4") }
        let invalid = clip("invalid.mp4")
        let expected = Set(items.map(\.id))
        model.append([invalid] + items + items)
        // The ready-first queue can admit a fast alternate while an earlier
        // request is in flight. Validate the actual selection and the rejected
        // response independently, without fixing the order of network results.
        await expect("reject HTML and start video", seconds: 25) {
            guard let id = model.selected, expected.contains(id),
                  model.clips.first?.id == id, let active = model.players[id] else { return false }
            return active.timeControlStatus == .playing && active.currentTime().seconds > 0 &&
                model.players.values.filter { $0.rate > 0 }.count == 1 &&
                model.players[invalid.id] == nil && !model.pages.contains { $0.id == invalid.id } &&
                Diagnostics.events.contains { $0.0 == "candidate.rejected" }
        }
        guard let playing = model.clips.first, let player = model.players[playing.id] else {
            finish("FAIL missing active player")
            return
        }
        precondition(model.pages.count == expected.count && Set(model.pages.map(\.id)) == expected)
        print("PASS first playable fixture", items.firstIndex(of:playing) ?? -1)
        model.togglePlayback(playing)
        precondition(player.rate == 0)
        model.setMuted(true)
        precondition(player.isMuted)
        model.setMuted(false)
        precondition(!player.isMuted && player.volume == 1)
        precondition(model.downloadURL(playing)?.absoluteString == playing.url)
        model.beginScrub(playing.id,player:player)
        precondition(model.scrubbingID == playing.id)
        model.finishScrub(playing.id,player:player,target:1)
        await expect("seek to one second while paused") { abs(player.currentTime().seconds - 1) < 0.1 && player.rate == 0 }
        model.togglePlayback(playing)
        await expect("resume") { player.timeControlStatus == .playing }
        model.hold(playing.id, down: true)
        precondition(player.rate == 2)
        model.hold(playing.id, down: false)
        precondition(player.rate == 1)
        await expect("promotion") { player.currentItem?.preferredForwardBufferDuration == 30 }
        await expect("six measured ready buffers", seconds: 20) {
            Diagnostics.events.contains { $0.0 == "buffer.ready.count" && $0.1 == 6 }
        }
        precondition(model.clips.count == 7)
        let admitted = model.clips
        precondition(admitted.first?.id == playing.id && model.players.count == 7)
        for i in [1,2,1,2] {
            let target = admitted[i].id
            model.jump(target)
            await expect("selection and exclusive playback") {
                model.selected == target && model.players[target]?.timeControlStatus == .playing &&
                    model.players.values.filter { $0.rate > 0 }.count == 1
            }
        }
        await expect("refill after reverse navigation") {
            model.clips.count == 9 && Set(model.clips.map(\.id)) == expected &&
                Set(model.players.keys) == Set(model.clips.dropFirst(2).map(\.id))
        }
        model.setEnabled(false)
        precondition(model.players.values.allSatisfy { $0.rate == 0 })
        // A bookmark goes to a profile's independent online library, with
        // no local media copy or saved-download action.
        let saved = PricoveryBookmarks()
        saved.sync(model.profiles,current:first)
        precondition(saved.add(playing,profile:first,actual:URL(string:playing.url)))
        precondition(saved.add(playing,profile:first,actual:URL(string:playing.url)))
        precondition(saved.items.count == 1 && saved.showingBookmarks)
        let reopened = PricoveryBookmarks()
        reopened.sync(model.profiles,current:first)
        precondition(reopened.items.count == 1 && reopened.items[0].target == playing.url)
        let original = reopened.items[0]
        precondition(reopened.setLike(playing,profile:first,actual:nil,liked:true))
        reopened.markViewed(playing,profile:first,actual:nil)
        reopened.createList("Space")
        reopened.place(original,in:reopened.collections.playlists[0].id)
        if let second = model.profiles.first(where:{ $0.id != first }) {
            reopened.select(second.id)
            precondition(reopened.items.isEmpty)
            precondition(reopened.collections.history.isEmpty && reopened.collections.likes.isEmpty && reopened.collections.playlists.isEmpty)
        }
        reopened.select(first)
        precondition(reopened.isLiked(playing,profile:first))
        precondition(reopened.recent(playing,profile:first))
        precondition(reopened.collections.playlists.first?.entries.first?.id == original.id)
        let replay = PricoveryFeedModel()
        precondition(replay.replay(original))
        await expect("online bookmark replay") { replay.players[playing.id]?.timeControlStatus == .playing }
        replay.setEnabled(false)
        precondition(reopened.remove(original.id))
        var linked = PricoveryClip(url:"https://media.example/watch/5",title:"A lecture",thumbnail:nil)
        linked.linkedVideo = true
        precondition(reopened.add(linked,profile:first,actual:URL(string:"https://cdn.example/5.mp4?token=shortlived")))
        precondition(reopened.items.first?.target == linked.url)
        precondition(reopened.remove(reopened.items[0].id))
        reopened.select(first)
        precondition(reopened.items.isEmpty)
        model.block(playing,domain:false)
        precondition(model.excluded(URL(string:playing.url)!) && !model.excluded(URL(string:admitted[1].url)!))
        precondition(!model.clips.contains { $0.id == playing.id })
        model.createProfile("Pictures")
        precondition(model.exclusions.isEmpty)
        model.setEnabled(true)
        let images = ["png","gif","webp"].map { clip("test." + $0, "image") }
        let imageStart = ProcessInfo.processInfo.systemUptime
        model.append(images)
        // The per-request budget is 15 s. Keep an independent end-to-end limit.
        await expect("image decode", seconds: 20) { model.images.count == 3 && model.clips.count == 3 }
        precondition(model.clips.map(\.id) == images.map(\.id))
        if !ProcessInfo.processInfo.isLowPowerModeEnabled {
            precondition(Diagnostics.events.contains { $0.0 == "image.inflight" && $0.1 == 3 })
        }
        let elapsed = Int((ProcessInfo.processInfo.systemUptime - imageStart) * 1000)
        FileHandle.standardOutput.write(Data("IMAGE_BATCH_MS=\(elapsed)\n".utf8))
        model.createProfile("Switch")
        model.append([clip("slow.mp4")])
        try? await Task.sleep(nanoseconds: 100_000_000)
        model.selectProfile(first)
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        precondition(model.clips.isEmpty && model.players.isEmpty && model.images.isEmpty)
        precondition(model.exclusions.count == 1)
        model.unblock(model.exclusions[0])
        precondition(!model.excluded(URL(string:playing.url)!))
        let firstStore = PricoverySessions.store(profileID: first)
        let secondStore = PricoverySessions.store(profileID: UUID())
        let fixture = HTTPCookie(properties: [.name:"fixture", .value:"1", .domain:"media.example", .path:"/", .expires:Date().addingTimeInterval(600)])!
        await firstStore.httpCookieStore.setCookie(fixture)
        let ownerCookies = await firstStore.httpCookieStore.allCookies()
        let otherCookies = await secondStore.httpCookieStore.allCookies()
        precondition(ownerCookies.contains { $0.name == "fixture" } && !otherCookies.contains { $0.name == "fixture" })
        await firstStore.httpCookieStore.deleteCookie(fixture)
        precondition(PortraitScanner.sameSite("www.video.example", "m.video.example"))
        precondition(PortraitScanner.sameSite("mobile.site.co.uk", "site.co.uk"))
        precondition(!PortraitScanner.sameSite("www.site.example", "m.site.example.attacker.test"))
        precondition(!PortraitScanner.sameSite("one.site.example", "two.site.example"))
        precondition(!PortraitScanner.sameSite("m.test", "www.test"))
        guard await checkReelRecovery(profile:first) else { return }

        let origin = URL(string:"https://media.example/shorts")!
        let found = await PortraitScanner.collect(origin, profile: first, signedIn: false, load: { web, url in
            web.loadHTMLString("<a href='/shorts/42'>Science</a><a href='/news'>News</a>", baseURL: url)
        })
        guard found.count == 1, found.first?.portraitRank == 0 else { finish("FAIL WebKit scan count " + String(found.count) + " events " + String(describing: Diagnostics.events.suffix(6))); return }
        guard !Diagnostics.events.contains(where: { $0.0 == "privacy.blocker.failed" }) else { finish("FAIL blocker compilation"); return }
        guard Diagnostics.events.contains(where: { $0.0 == "privacy.filters.loaded" && $0.1 == 1 }) else { finish("FAIL filter loading"); return }
        // Verify a fresh WebKit page actually receives the persisted hint.
        let teaching = SitePrivacy.Rules(hidden: ["body>div:nth-of-type(1)"], media: "body>main:nth-of-type(1)>article>a:nth-of-type(1)")
        precondition(SitePrivacy.save(teaching, origin, first))
        let learned = await PortraitScanner.collect(origin, profile: first, signedIn: false, load: { web, url in
            web.loadHTMLString("<main><article><a href='/one'>One</a></article><article><a href='/two'>Two</a></article></main><div><a href='/shorts/ad'>Ad</a></div>", baseURL: url)
        })
        guard learned.count == 2 && learned.allSatisfy({ $0.taught == true }) else {
            finish("FAIL saved browser lesson " + String(learned.count) + " " + String(describing: Diagnostics.events.suffix(8))); return
        }
        // A single, nested scroller recycles one link. Page 4 contains an ad
        // and the page adds the final two rows only after reaching it.
        let scrolling = PortraitScanner()
        let listing = await scrolling.begin(origin,profile:first,signedIn:false,onGate:{}) { web,url in
            web.loadHTMLString("""
            <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
            <main style="width:100%;height:500px;overflow-y:scroll">
              <article style="height:2000px"><a style="display:block;position:sticky;top:0" href="/shorts/1">One</a></article>
            </main>
            <script>
            const feed=document.querySelector('main'),card=feed.firstElementChild,link=card.firstElementChild;
            let turn=1;
            feed.addEventListener('scroll',()=>{
              if(turn>=6)return;
              turn++;
              if(turn===4)setTimeout(()=>{card.style.height='3000px'},120);
              card.toggleAttribute('data-ad-slot',turn===4);
              link.setAttribute('href','/shorts/'+turn);
            });
            </script>
            """,baseURL:url)
        }
        let next = await scrolling.more(profile:first,onGate:{})
        scrolling.close()
        let ids = (listing+next).compactMap { URL(string:$0.url)?.lastPathComponent }
        guard ids == ["1","2","3","5","6"] else {
            finish("FAIL reused taught element and ad scroll " + String(describing:ids) + " " + String(describing:Diagnostics.events.suffix(10))); return
        }
        print("PASS nested WebKit pagination with a recycled link, ad and delayed rows")
        guard await checkContinuation(first) else { return }
        let hoverRules = SitePrivacy.Rules(media:"body>article:nth-of-type(1)>video:nth-of-type(1)", previewMode:"linked")
        precondition(SitePrivacy.save(hoverRules, origin, first))
        let otherProfile = UUID()
        precondition(SitePrivacy.rules(origin, otherProfile).previewMode == "linked")
        precondition(SitePrivacy.rules(origin, otherProfile).hidden.isEmpty)
        precondition(!SitePrivacy.inspecting(origin, first))
        SitePrivacy.setInspect(true,page:origin,profile:first)
        precondition(SitePrivacy.inspecting(origin,first))
        precondition(!SitePrivacy.inspecting(origin,otherProfile))
        precondition(!SitePrivacy.inspecting(URL(string:"https://other.example/")!,first))
        SitePrivacy.setInspect(false,page:origin,profile:first)
        precondition(!SitePrivacy.inspecting(origin,first))
        print("PASS site layout methods shared, hidden elements and inspection isolated")
        let hover = await PortraitScanner.collect(origin,profile:first,signedIn:false, load: { web,url in
            web.loadHTMLString("""
            <!doctype html><article><video muted loop data-src="/teaser.mp4" width="300" height="200"></video>
            <a href="/detail/982">Watch the full video</a></article>
            """,baseURL:url)
        })
        guard hover.count == 1, let card = hover.first, card.url == "https://media.example/detail/982",
              card.taught == true, card.linkedVideo == true,
              !card.allowsPlayback(URL(string:"https://media.example/teaser.mp4")!) else {
            finish("FAIL full-video teaching " + String(hover.count)); return
        }
        let full = await PortraitScanner.collect(URL(string:card.url)!,profile:first,signedIn:false,singlePage:true, load: { web,url in
            web.loadHTMLString("<video controls data-src='/full.mp4'></video>",baseURL:url)
        })
        guard full.count == 1, full.first?.url == "https://media.example/full.mp4" else {
            finish("FAIL full video on detail page"); return
        }
        print("PASS per-profile preview mode and full media resolution")
        precondition(SitePrivacy.save(SitePrivacy.Rules(), origin, first))
        var gate = false
        let blocked = await PortraitScanner.collect(origin, profile: first, signedIn: false, onGate: { gate = true }, load: { web, url in
            web.loadHTMLString("<div role='dialog'>Verify your age</div><a href='/shorts/42'>Science</a>", baseURL: url)
        })
        guard blocked.isEmpty && gate else { finish("FAIL manual verification boundary"); return }
        let rules = SitePrivacy.Rules(hidden: ["body>div:nth-of-type(1)"], media: "body>a:nth-of-type(1)")
        precondition(SitePrivacy.save(rules, origin, first))
        precondition(SitePrivacy.rules(origin, UUID()).hidden.isEmpty)
        precondition(SitePrivacy.rules(URL(string: "https://other.example/")!, first).hidden.isEmpty)
        precondition(SitePrivacy.rules(origin, first).media == rules.media)
        model.discover(base + "probe.m3u8", busy: false, focus: true)
        await expect("HLS playback", seconds: 15) {
            (model.players[base + "probe.m3u8"]?.currentTime().seconds ?? 0) > 0
        }
        guard let item = model.clips.first else { return }
        let live = PricoveryClip(url:item.url,title:"Astronomy at www.Nasa.Com/video?id=private",thumbnail:nil,
            originalPage:"https://www.nasa.com/video",tags:["Nasa","com","video","space","https://www.nasa.com/secret?q=hidden"])
        precondition(Set(live.interestTags) == Set(["astronomy","space"]))
        model.addInterest("NASA")
        precondition(model.activeProfile.preferredTags.contains("nasa"))
        model.feedback(live, delta: 3)
        let liked = model.activeProfile.learnedTags
        precondition(liked["astronomy"] != nil && liked["space"] != nil)
        precondition(liked["nasa"] == nil && liked["com"] == nil && liked["video"] == nil)
        model.feedback(live, delta: 3, toggle: false)
        precondition(model.activeProfile.learnedTags == liked)
        model.feedback(live, delta: -3)
        precondition(model.activeProfile.learnedTags != liked && model.reactions[live.id] == -3)
        model.feedback(live, delta: -3)
        precondition(model.reactions[live.id] == nil)
        model.clearLearnedInterests()
        precondition(model.activeProfile.learnedTags.isEmpty)
        model.setEnabled(false)
        checkOrderAndCorrections()
        checkReviewedFeed()
        if !ProcessInfo.processInfo.isLowPowerModeEnabled {
            model.createProfile("Held head")
            let slow = clip("held.mp4"), photo = clip("ready.png","image")
            model.setEnabled(true)
            model.append([slow,photo])
            await expect("ready photo passes blocked video without losing it", seconds:5) {
                model.selected == photo.id && model.images[photo.id] != nil &&
                model.pages.contains(where:{ $0.id == slow.id }) &&
                Diagnostics.events.contains(where:{ $0.0 == "queue.readyFirst" })
            }
            model.setEnabled(false)
        } else {
            finish("BLOCKED ready-first check requires Low Power Mode off")
            return
        }
        guard await checkSamplePlayback(base) else { finish("FAIL moving preview or trial teardown"); return }
        checkLessonEditor()
        finish("PASS")
    }

    private func checkContinuation(_ profile: UUID) async -> Bool {
        let listing = URL(string:"https://queue.test/playlist?list=ABC&token=secret")!
        let clean = URL(string:"https://queue.test/playlist?list=ABC")!
        let first = URL(string:"https://queue.test/video?Id=1")!
        precondition(PricoveryProfilePolicy.listingURL(listing) == clean)
        precondition(PricoveryProfilePolicy.feedEntry(start:listing,current:first) == clean)
        precondition(FeedContinuation.collectionLink(clean,owner:first) == clean)
        precondition(FeedContinuation.collectionLink(first,owner:clean) == nil)
        let short = PricoveryClip(url:"https://m.youtube.com/shorts/0abcdefghi1",title:"",thumbnail:nil)
        let watch = PricoveryClip(url:"https://www.youtube.com/watch?v=0abcdefghi1",title:"",thumbnail:nil)
        precondition(short.stableKey == watch.stableKey)
        for taught in [false,true] {
            let origin = URL(string:taught ? "https://taught.test/feed" : "https://fresh.test/feed")!
            let scanner = PortraitScanner()
            let plan = FeedContinuation(direction:.next,route:"video",idKey:"id")
            let start = taught ? 6 : 0
            if taught {
                precondition(SitePrivacy.save(SitePrivacy.Rules(continuation:plan),origin,profile))
                precondition(SitePrivacy.rules(origin,UUID()).continuation == plan)
                let examples = (1...6).map { number in
                    PricoveryClip(url:"https://taught.test/video?Id=\(number)",title:"",thumbnail:nil)
                }
                scanner.seed(examples)
            }
            var gated = false
            var got = await scanner.begin(origin,profile:profile,signedIn:false,onGate:{ gated = true }) { web,page in
                web.loadHTMLString("""
                <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
                <main data-player><div poster="still"></div>
                <a id="post" href="/video?Id=1">Open video</a>
                <button aria-label="Next video" style="width:200px;height:60px"
                    onclick="document.getElementById('post').href='/video?Id='+(++n)">Next video</button></main>
                <script>let n=1;</script>
                """,baseURL:page)
            }
            for _ in 0..<4 {
                if got.count + start >= 13 || !scanner.canAdvance { break }
                let more = await scanner.more(profile:profile,onGate:{ gated = true })
                got.append(contentsOf:more)
            }
            scanner.close()
            let actual = got.compactMap { Int($0.url.components(separatedBy:"?Id=").last ?? "") }
            guard !gated, Array(actual.prefix(13-start)) == Array((start+1)...13) else {
                finish("FAIL continue past examples \(start) got \(actual)"); return false
            }
        }
        print("PASS WebKit Next video after fresh start and saved examples, playlist ID and Short identity")
        return true
    }

    private func checkSamplePlayback(_ base: String) async -> Bool {
        let post = URL(string:"https://resolve.test/reels/42")!
        let streams = await model.browserStreams(post,profile:model.profileID)
        let other = await model.browserStreams(post,profile:UUID())
        guard streams.map({ $0.lastPathComponent }) == ["primary.m3u8","video.mp4","high.m3u8"],
              other.isEmpty else { return false }
        let feed = URL(string:"https://resolve.test/reels")!
        guard PricoveryProfilePolicy.feedEntry(start:feed,current:post) == feed,
              PricoveryProfilePolicy.feedEntry(start:feed,current:streams[1]) == nil else { return false }
        let sample = PricoverySamplePlayer()
        let movie = AVPlayerItem(url:URL(string:base + "trial.mp4")!)
        let first = await sample.checkItem(movie,seconds:7,keep:true)
        guard first == .video, sample.player.isMuted, sample.player.currentItem === movie else { return false }
        let verified = sample.detach()
        sample.reset()
        guard verified.currentItem === movie, verified.rate == 0, sample.player.currentItem == nil else { return false }
        verified.replaceCurrentItem(with:nil)
        let invalid = AVPlayerItem(url:URL(string:base + "invalid.mp4")!)
        let second = await sample.checkItem(invalid,seconds:3,keep:false)
        guard second != .video, sample.player.currentItem == nil else { return false }
        let held = AVPlayerItem(url:URL(string:base + "held.mp4")!)
        let active = Task { @MainActor in await sample.checkItem(held,seconds:5,keep:true) }
        try? await Task.sleep(nanoseconds:150_000_000)
        sample.reset()
        let outcome = await active.value
        guard outcome == .cancelled, sample.player.currentItem == nil else { return false }
        print("PASS muted moving preview, no HTML success, cancellation and release")
        return true
    }

    private func checkLessonEditor() {
        let catalog = PricoveryFeedModel()
        catalog.createProfile("Teaching")
        let me = catalog.profileID, other = UUID()
        let page = URL(string:"https://lessons.test/shorts/89?id=private")!
        let next = URL(string:"https://lessons.test/shorts/90")!
        let label = "body>article>button:nth-of-type(1)"
        let rules = SitePrivacy.Rules(hidden:["body>aside"],media:"resource:post:resolve:abc",enabled:false,previewMode:"inline")
        precondition(SitePrivacy.save(rules,page,me))
        precondition(SitePrivacy.storeFields([label:"play"],page:page,profile:me))
        precondition(SitePrivacy.setTryPlay(true,page:page,profile:me))
        precondition(SitePrivacy.shouldTryPlay(page,me) && !SitePrivacy.shouldTryPlay(next,me) && !SitePrivacy.shouldTryPlay(next,other))
        precondition(SitePrivacy.save(SitePrivacy.Rules(hidden:["body>nav"]),next,other,publishMethod:false))
        precondition(catalog.rememberLesson(page,session:true) != nil)
        func record() -> SitePrivacy.SiteRecord? {
            SitePrivacy.records(me,sources:catalog.activeProfile.sources).first { $0.host == "lessons.test" }
        }
        let original = record()!
        precondition(original.layouts.count == 1 && original.layouts.first?.route == "shorts/*")
        precondition(original.starts.count == 1 && original.local?.hidden.count == 1)
        var edited = original
        edited.layouts[0].labels.removeAll()
        edited.layouts[0].preview = "linked"
        edited.local?.enabled = true
        precondition(catalog.applyLessonEdit(original,edited,profile:me))
        precondition(!catalog.applyLessonEdit(original,edited,profile:me))
        precondition(SitePrivacy.rules(page,me).previewMode == "linked" && SitePrivacy.rules(next,other).previewMode == nil && SitePrivacy.fields(next,other).isEmpty)
        let saved = record()!
        var clear = saved
        clear.starts = []
        clear.local = nil
        clear.layouts = []
        precondition(catalog.applyLessonEdit(saved,clear,profile:me))
        precondition(record() == nil && !SitePrivacy.shouldTryPlay(page,me))
        precondition(SitePrivacy.rules(next,other).hidden == ["body>nav"] && SitePrivacy.rules(page,other).media == nil)
        precondition(catalog.activeProfile.sources.count == 1 && catalog.activeProfile.sources.first?.useSession == true)
        precondition(catalog.activeProfile.sources.first?.taughtPage == nil)
        print("PASS old lesson lookup, edit, stale write refusal, profile-safe reset and preservation of sources")
    }

    private func checkReelRecovery(profile: UUID) async -> Bool {
        guard let start = PricoveryFeedModel.sourceInputURL("www.sample.test/video?Id="),
              let first = PricoveryFeedModel.sourceInputURL("www.sample.test/video?id=1"),
              let second = PricoveryFeedModel.sourceInputURL("www.sample.test/video?id=2"),
              let mobile = PricoveryFeedModel.sourceInputURL("m.Youtube.Com/shorts") else {
            finish("FAIL reel source syntax")
            return false
        }
        precondition(PricoveryFeedModel.emptyQueryFeed(start))
        precondition(PricoveryProfilePolicy.feedEntry(start:start,current:first) == start)
        let swiped = URL(string:"https://m.youtube.com/shorts/abcdefgh123?token=redacted")!
        precondition(PricoveryProfilePolicy.feedEntry(start:mobile,current:swiped)?.absoluteString == "https://m.youtube.com/shorts")
        precondition(PricoveryProfilePolicy.feedEntry(start:mobile,current:first)?.host == first.host)
        precondition(!PricoveryFeedModel.emptyQueryFeed(first) && PricoveryFeedModel.queryFeed(first))
        precondition(PricoveryProfilePolicy.listingURL(start)?.query == "Id=")
        precondition(PricoveryProfilePolicy.listingURL(first)?.query == "id=1")
        precondition(PortraitScanner.sameListing(start,first,detail:false))
        precondition(!PortraitScanner.sameListing(start,first,detail:true))
        precondition(!PortraitScanner.sameListing(start,mobile,detail:false))
        precondition(!PortraitScanner.sameListing(start,URL(string:"http://www.sample.test/video?id=1"),detail:false))
        let rows = await PortraitScanner.collect(start,profile:profile,signedIn:false, load: { web,url in
            web.loadHTMLString("""
            <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
            <a href="?id=1"><img width="260" height="360" data-src="/a.jpg"></a>
            <a href="?id=2"><img width="260" height="360" data-src="/b.jpg"></a>
            """,baseURL:url)
        })
        guard rows.map(\.url) == [first.absoluteString,second.absoluteString],
              rows.allSatisfy({ $0.linkedVideo == true && !$0.isImage }) else {
            finish("FAIL query thumbnails")
            return false
        }
        let mobileRows = await PortraitScanner.collect(mobile,profile:profile,signedIn:false, load: { web,url in
            web.loadHTMLString("""
            <!doctype html><link rel="canonical" href="https://www.youtube.com/shorts/abcdefgh123">
            """,baseURL:url)
        })
        guard mobileRows.count == 1, mobileRows.first?.url.lowercased() == "https://m.youtube.com/shorts/abcdefgh123" else {
            finish("FAIL mobile canonical")
            return false
        }
        let changing = await PortraitScanner.collect(start,profile:profile,signedIn:false, load: { web,url in
            web.loadHTMLString("""
            <!doctype html><body><script>
            setTimeout(()=>history.replaceState(null,'','?id=2'),400)
            </script>
            """,baseURL:url)
        })
        guard changing.contains(where:{ $0.url == second.absoluteString }) else {
            finish("FAIL history changed during scan")
            return false
        }
        var browser: WKWebView?
        _ = await PortraitScanner.collect(first,profile:profile,signedIn:false, load: { web,url in
            browser = web
            web.loadHTMLString("""
            <!doctype html><a href="?id=2"><img width="250" height="160" data-src="/poster.jpg"></a>
            <video controls data-src="https://cdn.test/one.mp4?token=sample"></video>
            """,baseURL:url)
        })
        guard let web = browser,
              let rows = await SitePrivacy.inspect(web,page:first,profile:profile),
              let link = rows.first(where:{ !$0.openHost.isEmpty }),
              let stream = rows.first(where:{ $0.canUse }) else {
            finish("FAIL actionable inspector")
            return false
        }
        let args: [String:Any] = ["origin":"https://www.sample.test","actionIndex":link.id,"action":"open"]
        let destination = await SitePrivacy.run(web,SitePrivacy.inventory,arguments:args,as:String.self)
        guard destination == second.absoluteString else { finish("FAIL inspector destination"); return false }
        let use: [String:Any] = ["origin":"https://www.sample.test","actionIndex":stream.id,"action":"use"]
        guard let json = await SitePrivacy.run(web,SitePrivacy.inventory,arguments:use,as:String.self),
              let selected = try? JSONDecoder().decode(SitePrivacy.StreamChoice.self,from:Data(json.utf8)),
              selected.url.lastPathComponent == "one.mp4",
              !selected.method.contains("sample"), !selected.method.contains("cdn.test"),
              SitePrivacy.save(SitePrivacy.Rules(media:selected.method),first,profile) else {
            finish("FAIL inspector method")
            return false
        }
        // Confirm that inspecting a single preview does not save another lesson.
        let previewArgs: [String:Any] = ["origin":"https://www.sample.test","actionIndex":stream.id,"action":"preview"]
        guard let sample = await SitePrivacy.run(web,SitePrivacy.inventory,arguments:previewArgs,as:String.self),
              let visual = try? JSONDecoder().decode(SitePrivacy.Sample.self,from:Data(sample.utf8)),
              visual.url == selected.url,
              SitePrivacy.rules(first,profile).media == selected.method else {
            finish("FAIL preview selection identity"); return false
        }
        // Exercise the same hit-testing script against an actual WKWebView.
        // The top opaque mask ignores pointer events and covers a second layer.
        let layers = """
        const movie=document.querySelector('video');
        movie.style.cssText='position:fixed;inset:0;width:100%;height:100%;z-index:10';
        for(const tag of ['aside','section']){
            const cover=document.createElement(tag);
            cover.style.cssText='position:fixed;inset:0;background:black;z-index:20;display:grid!important';
            if(tag==='section')cover.style.pointerEvents='none';
            document.body.appendChild(cover);
        }
        return true;
        """
        guard await SitePrivacy.run(web,layers,arguments:[:],as:Bool.self) == true else {
            finish("FAIL prepare visual picker"); return false
        }
        struct Visual: Decodable {
            struct Box: Decodable { let selector, tag: String }
            let boxes: [Box]
            let count: Int
        }
        func hit(_ command: String, _ key: String = "") async -> Visual? {
            let input: [String:Any] = ["origin":"https://www.sample.test","command":command,"selection":key,"px":0.5,"py":0.5]
            guard let raw = await SitePrivacy.run(web,SitePrivacy.visualPicker,arguments:input,as:String.self) else { return nil }
            return try? JSONDecoder().decode(Visual.self,from:Data(raw.utf8))
        }
        guard let top = await hit("pick"), let section = top.boxes.first, section.tag == "section",
              let middle = await hit("hide",section.selector), let aside = middle.boxes.first, aside.tag == "aside",
              let bottom = await hit("hide",aside.selector), bottom.count == 2, bottom.boxes.first?.tag == "video",
              let undo = await hit("undo"), undo.count == 1,
              let reset = await hit("restore"), reset.count == 0,
              let restored = await hit("pick"), restored.boxes.first?.tag == "section" else {
            finish("FAIL WebKit stacked layers or undo"); return false
        }
        print("PASS reversible foreground picker over two opaque layers")
        guard await checkLayout(web,first,profile) else { finish("FAIL page labels and same-URL playback"); return false }
        let rotated = await PortraitScanner.collect(second,profile:profile,signedIn:false,singlePage:true, load: { web,url in
            web.loadHTMLString("<video controls data-src='https://cdn.test/two.mp4?token=changed'></video>",baseURL:url)
        })
        guard rotated.contains(where:{ $0.url.hasSuffix("/two.mp4?token=changed") && $0.taught == true }) else {
            finish("FAIL detail lesson after URL change")
            return false
        }
        print("PASS query feed, thumbnail links, mobile canonical, history change and stream teaching")
        return true
    }


    private func checkLayout(_ web: WKWebView, _ page: URL, _ profile: UUID) async -> Bool {
        let start = """
        document.body.innerHTML='<main>'+[1,2].map(i=>'<article><span>@test_'+i+'</span><p>Post '+i+'</p>'+
        '<img data-src="/user'+i+'.jpg" width="500" height="500">'+
        '<img data-src="/cover'+i+'.jpg" width="500" height="800">'+
        '<video controls data-src="/full'+i+'.mp4"></video>'+
        '<a href="/detail?id='+i+'">Post</a></article>').join('')+'</main>';
        return true;
        """
        guard await SitePrivacy.run(web,start,arguments:[:],as:Bool.self) == true else { return false }
        let base = "body>main:nth-of-type(1)>article"
        let fields = [base:"post",base+">span:nth-of-type(1)":"creator",base+">p:nth-of-type(1)":"caption",
                      base+">img:nth-of-type(1)":"avatar",base+">img:nth-of-type(2)":"thumbnail",
                      base+">video:nth-of-type(1)":"video",base+">a:nth-of-type(1)":"permalink"]
        guard !SitePrivacy.storeFields(["body>script[foo]":"creator"],page:page,profile:profile),
              SitePrivacy.storeFields(fields,page:page,profile:profile),
              SitePrivacy.fields(page,UUID()) == fields else { return false }
        defer { _ = SitePrivacy.storeFields([:],page:page,profile:profile) }
        await SitePrivacy.applyFields(web,page:page,profile:profile)
        guard let scan = await PortraitScanner.read(web),
              scan.items.contains(where:{ $0.url.hasSuffix("/full2.mp4") && $0.creator == "@test_2"
                  && $0.caption == "Post 2" && $0.thumbnail?.hasSuffix("/cover2.jpg") == true
                  && $0.postLink?.hasSuffix("/detail?id=2") == true }),
              !scan.items.contains(where:{ $0.isImage }) else { return false }
        let change = """
        document.querySelector('video').dataset.src='/updated.mp4';
        document.querySelector('p').textContent='Updated';
        document.querySelector('a').href='/detail?id=77';
        return true;
        """
        guard await SitePrivacy.run(web,change,arguments:[:],as:Bool.self) == true,
              let updated = await PortraitScanner.read(web),
              updated.items.contains(where:{ $0.url.hasSuffix("/updated.mp4") && $0.caption == "Updated"
                  && $0.postLink?.hasSuffix("/detail?id=77") == true }) else { return false }
        guard let sample = await PricoverySourceTrial.snapshot(web,page:page,profile:profile),
              let first = sample.rows.first(where:{ $0.url.path == "/updated.mp4" }),
              let second = sample.rows.first(where:{ $0.url.path == "/full2.mp4" }),
              first.method == second.method, first.post != second.post else { return false }
        var report = PricoverySourceTrial.Method(id:first.method,host:first.host)
        report.record(first,result:.video)
        let rotated = PricoverySourceTrial.Candidate(id:3,url:URL(string:first.url.absoluteString + "?token=other")!,
            method:first.method,host:first.host,post:"id:alternative",playing:false)
        report.record(rotated,result:.video)
        report.record(second,result:.timeout)
        precondition(report.posts.count == 1 && report.timedOut.count == 1)
        report.record(second,result:.video)
        precondition(report.posts.count == 2)
        precondition(PricoverySourceTrial.ordered([first,second,first]).count == 2)
        print("PASS isolated page labels, field association, recycled player and distinct playable posts")
        return true
    }

    private func checkReviewedFeed() {
        let listing = URL(string:"https://site.test/feed")!
        let a = URL(string:"https://site.test/watch?Id=11")!
        let b = URL(string:"https://site.test/watch?Id=22")!
        let elsewhere = URL(string:"https://other.test/feed")!
        var scan = FeedSurvey(entry:listing,page:listing,mode:.manual)
        let rule = "resource:player:mp4:abc0"
        func signal(_ number: Int, _ token: String) -> PricoverySourceTrial.Snapshot {
            let resource = URL(string:"https://cdn.test/\(number).mp4?token=\(token)")!
            let c = PricoverySourceTrial.Candidate(id:0,url:resource,method:rule,host:"cdn.test",
                                                     post:"id:\(number)",playing:true)
            return PricoverySourceTrial.Snapshot(rows:[c],opaque:false,playing:true)
        }
        scan.record([],signal(11,"a"),at:a,position:1)
        scan.record([],signal(11,"b"),at:a,position:2)
        precondition(scan.total == 1 && !scan.repeated(rule))
        scan.record([],nil,at:listing,position:3)
        scan.record([],signal(22,"c"),at:b,position:4)
        precondition(scan.total == 2 && scan.repeated(rule) && scan.entry == listing)
        precondition(scan.samples.map { $0.clip.stableKey } == [a.absoluteString,b.absoluteString])
        precondition(FeedSurvey.detail(elsewhere,from:listing) == nil)
        scan.record([],signal(33,"d"),at:elsewhere,position:5)
        precondition(scan.total == 2)
        var network = FeedSurvey(entry:listing,page:listing,mode:.manual)
        let request = PricoverySourceTrial.Candidate(id:1,url:URL(string:"https://cdn.test/live.m3u8")!,
            method:"resource:request:m3u8:ad2",host:"cdn.test",post:"",playing:false)
        let warmed = PricoverySourceTrial.Candidate(id:2,url:URL(string:"https://cdn.test/other.mp4")!,
            method:"resource:request:mp4:ad2",host:"cdn.test",post:"",playing:false)
        network.record([],PricoverySourceTrial.Snapshot(rows:[warmed],opaque:true,playing:false),at:listing,position:0)
        precondition(network.total == 0)
        network.record([],PricoverySourceTrial.Snapshot(rows:[warmed,request],opaque:true,playing:true),at:listing,position:1)
        precondition(network.total == 1 && network.samples.first?.clip.url == request.url.absoluteString)
        precondition(network.samples.first?.playing == false)
        let old = PricoveryClip(url:"https://cdn.test/cover.jpg",title:"",thumbnail:nil,kind:"image",
                                 accountSource:listing.absoluteString,postLink:a.absoluteString)
        precondition(PricoveryFeedModel.matchesPreview(old,with:scan.samples[0].clip))
        precondition(!PricoveryFeedModel.matchesPreview(old,with:scan.samples[1].clip))
        model.createProfile("Reviewed")
        model.addSource(listing)
        model.addSource(elsewhere)
        let unrelated = PricoveryClip(url:"https://other.test/p.png",title:"",thumbnail:nil,kind:"image",
                                       accountSource:elsewhere.absoluteString)
        let fresh = PricoveryClip(url:"https://cdn.test/fresh.jpg",title:"",thumbnail:nil,kind:"image")
        model.clips = [old,unrelated]
        model.jump(old.id)
        let fail = ReviewedFeed(rows:[],focus:scan.samples[0].clip,ignored:[],actual:nil,player:nil,image:nil,replace:true)
        precondition(!model.installReviewed(fail,owner:listing) && model.pages == [old,unrelated])
        let preview = PricoveryImagePayload(preview:UIImage(),data:Data(),mime:"image/jpeg")
        let approved = ReviewedFeed(rows:[],focus:fresh,ignored:[],actual:nil,player:nil,image:preview,replace:true)
        precondition(model.installReviewed(approved,owner:listing))
        precondition(model.selected == fresh.id && model.pages.map(\.id) == [fresh.id,unrelated.id])
        let preserve = ReviewedFeed(rows:[],focus:old,ignored:[],actual:nil,player:nil,image:preview,replace:false)
        precondition(model.installReviewed(preserve,owner:listing) && model.pages.count == 3)
        print("PASS manual tap, back, repeated posts, failed preview, scoped replacement and merge")
    }

    private func checkOrderAndCorrections() {
        // Keep playback off. These six synthetic hosts must never be requested.
        model.createProfile("Six local queues")
        let sites = (0..<6).map { URL(string:"https://site\($0).example/feed")! }
        let groups: [[PricoveryClip]] = sites.map { site in
            model.addSource(site)
            return (0..<12).map { index in
                PricoveryClip(url:site.appendingPathComponent(String(index)+".mp4").absoluteString,
                               title:"Science",thumbnail:nil,kind:"directVideo",accountSource:site.absoluteString)
            }
        }
        for group in groups { model.append(group) }
        precondition(model.pages.count == 72)
        precondition(Set(model.pages.prefix(12).compactMap(\.accountSource)) == Set(sites.map(\.absoluteString)))
        let target = groups[5][10]
        model.jump(target.id)
        precondition(model.selected == target.id)
        let first = model.activeProfile.sources[0]
        model.setSourceEnabled(false,source:first)
        model.append(groups.flatMap { $0 })
        precondition(model.pages.count == 60 && !model.pages.contains(where:{ $0.accountSource == first.url }))
        print("PASS six-source pending order, exact jump, disabled site")
        do {
            model.createProfile("Card siblings")
            let page = URL(string:"https://cards.example/feed")!
            model.addSource(page)
            let tiles = (1...14).map { i in
                PricoveryClip(url:"https://cdn.example/card\(i).jpg",title:"",thumbnail:nil,kind:"image",
                    accountSource:page.absoluteString,postLink:"https://cards.example/posts/\(i)")
            }
            model.append(Array(tiles.prefix(8)))
            model.jump(tiles[0].id)
            model.changeInterpretation(tiles[0],photo:false)
            model.append(Array(tiles.suffix(6)))
            let stored = SitePrivacy.rules(page,UUID()).continuation
            precondition(stored?.thumbnailGroup != nil)
            precondition(model.pages.count == 14 && model.pages.allSatisfy { !$0.isImage && $0.linkedVideo == true && $0.url == $0.postLink })
            var photo = PricoveryClip(url:"https://cdn.example/summer.jpg",title:"",thumbnail:nil,kind:"image",
                accountSource:page.absoluteString,postLink:"https://cards.example/photos/summer")
            model.append([photo])
            precondition(model.pages.contains { $0.id == photo.id && $0.isImage })
            photo.postLink = "https://unrelated.example/posts/15"
            precondition(PricoveryFeedModel.correctedCard(photo,owner:page,group:stored!.thumbnailGroup!) == nil)
            model.createProfile("Reopen matching page")
            model.addSource(page)
            model.append([tiles[12]])
            precondition(model.pages.first?.url == tiles[12].postLink && model.pages.count == 1)
            precondition(SitePrivacy.save(SitePrivacy.Rules(),page,model.profileID))
            print("PASS thumbnail corrections reach existing and future siblings, preserve unrelated photos, and reload")
        }
        model.createProfile("Correction")
        var image = PricoveryClip(url:"https://cdn.example/cover.jpg?token=one", title:"Default site keywords @evil_and_based",
                                   thumbnail:nil,kind:"image",accountSource:"https://site.example/feed",
                                   tags:["default site keywords","@evil_and_based","evil_and_based","science"])
        image.creator = "evil_and_based"
        image.postLink = "https://site.example/posts/42"
        image.caption = "Source description"
        precondition(image.interestTags == ["science"])
        precondition(model.canCorrect(image,photo:false))
        var foreign = image
        foreign.postLink = "https://unrelated.example/posts/42"
        precondition(!model.canCorrect(foreign,photo:false))
        model.append([image])
        model.jump(image.id)
        model.changeInterpretation(image,photo:false)
        guard let full = model.pages.first else { preconditionFailure("lost corrected post") }
        precondition(full.id == image.id && full.url == image.postLink && full.linkedVideo == true)
        precondition(full.creator == image.creator && full.caption == image.caption)
        precondition(full.previewURLs?.contains(image.url) == true)
        model.block(full,domain:false)
        var another = PricoveryClip(url:"https://cdn.example/other.mp4?token=two",title:"Rotated stream",
                                    thumbnail:nil,kind:"directVideo",postLink:image.postLink)
        model.append([another])
        precondition(model.pages.isEmpty)
        another.postLink = "https://site.example/posts/43"
        model.append([another])
        precondition(model.pages.count == 1)
        let owner = model.profileID
        model.createProfile("Other accounts")
        model.append([image])
        precondition(model.pages.count == 1 && model.exclusions.isEmpty)
        model.selectProfile(owner)
        model.append([image])
        precondition(model.pages.isEmpty && model.exclusions.count == 1)
        print("PASS creator hygiene, correction identity, ad exclusion across stream changes and profiles")
        let expiry = PricoveryBookmarks.Entry(id:"saved",owner:owner,title:"Carousel",target:image.url,
            kind:"image",sourceKey:nil,linked:false,saved:Date(),post:image.postLink,child:1)
        let other = PricoveryClip(url:"https://cdn.example/other.jpg",title:"Other",thumbnail:nil,kind:"image")
        let same = PricoveryClip(url:"https://cdn.example/cover.jpg?token=two",title:"Saved",thumbnail:nil,kind:"image")
        var reordered = other
        reordered.gallery = [same,other]
        reordered.postLink = image.postLink
        precondition(PricoveryFeedModel.refreshedResource(expiry,in:[reordered])?.url == same.url)
        precondition(PricoveryFeedModel.refreshedResource(expiry,in:[other]) == nil)
        print("PASS expired carousel resource uses stable match, never a neighbor at the previous index")

        model.createProfile("One source")
        let page = URL(string:"https://site.example/feed")!
        model.addSource(page)
        var still = image
        still.postLink = nil
        var waiting = other
        waiting.accountSource = page.absoluteString
        model.clips = [still]
        model.append([waiting])
        model.jump(still.id)
        let resolved = PricoveryClip(url:"https://site.example/posts/42",title:"Test",thumbnail:nil,
            taught:true,linkedVideo:true,previewURLs:[still.url])
        model.teach(still,as:.thumbnail)
        model.acceptFeedResults([resolved],owner:page,fixThumbnail:still.id)
        precondition(model.pages.count == 2 && model.selected == still.id)
        precondition(model.pages.contains(where:{ $0.id == still.id && $0.url == resolved.url }))
        precondition(model.pages.contains(where:{ $0.id == waiting.id && $0.url == waiting.url }))
        print("PASS a confirmed full link preserves the visible slot and unrelated posts")
        guard let rule = model.directoryRule(resolved) else { preconditionFailure("missing path choice") }
        model.blockDirectory(rule)
        precondition(model.excluded(URL(string:"https://site.example/posts/section/99?token=changed")!))
        precondition(!model.excluded(URL(string:"https://site.example/posts-old/99")!))
        precondition(!model.excluded(URL(string:"https://unrelated.example/posts/99")!))
        precondition(!rule.exclusion.id.contains("posts"))
        model.unblock(rule.exclusion)
        precondition(!model.excluded(URL(string:resolved.url)!))
        print("PASS path boundary, descendant matching, host isolation and Undo")
    }
}
