@main struct PairUIFixture: App {
    init() {
        if ProcessInfo.processInfo.arguments.contains("resetMediaMute") { UserDefaults.standard.removeObject(forKey:"pricovery.muted") }
        if ProcessInfo.processInfo.arguments.contains("resetDebug") {
            UserDefaults.standard.removeObject(forKey:PricoveryDebugToastPreference.defaultsKey)
        }
    }
    var body: some Scene { WindowGroup {
        if ProcessInfo.processInfo.arguments.contains("hot18refill") { Hot18RefillFixture(local:"http://127.0.0.1:PROBEPORT/") }
        else if ProcessInfo.processInfo.arguments.contains("refill") { RefillFixture(local:"http://127.0.0.1:PROBEPORT/") }
        else if ProcessInfo.processInfo.arguments.contains("media") { MediaFixture(local:"http://127.0.0.1:PROBEPORT/") }
        else if ProcessInfo.processInfo.arguments.contains("lists") { ListFixture(local:"http://127.0.0.1:PROBEPORT/") }
        else if ProcessInfo.processInfo.arguments.contains("transition") { TransitionFixture(local:"http://127.0.0.1:PROBEPORT/") } else if ProcessInfo.processInfo.arguments.contains("context") { ContextFixture(local:"http://127.0.0.1:PROBEPORT/") } else if ProcessInfo.processInfo.arguments.contains("debug") { DebugFixture() } else { PairFixtureRoot() } } }
}

@MainActor private struct PairFixtureRoot: View {
    @StateObject private var model = PricoveryFeedModel()
    @StateObject private var ledger = PricoveryBookmarks()
    @State private var survey: FeedSurvey?
    @State private var result = ""
    @State private var detachedRefresh=false
    @State private var mode = ProcessInfo.processInfo.arguments.contains("baseline") ? "baseline" : ProcessInfo.processInfo.arguments.contains("classified") ? "classified" : ProcessInfo.processInfo.arguments.contains("correction") ? "correction" : "teach"
    let entry = URL(string:"https://snapshot.fixture.test/feed")!
    let local = "http://127.0.0.1:PROBEPORT/"
    private func photo(_ n:Int) -> PricoveryClip { .init(url:local+"\(n).png",title:"Poster \(n)",thumbnail:nil,kind:"image",accountSource:entry.absoluteString,postLink:"https://snapshot.fixture.test/watch?v=\(n)") }
    private func video(_ n:Int) -> PricoveryClip { .init(url:local+"\(n).mp4",title:"Video \(n)",thumbnail:n == 2 ? nil : local+"\(n).png",kind:"directVideo",accountSource:entry.absoluteString,postLink:"https://snapshot.fixture.test/watch?v=\(n)") }
    var body: some View {
        Group {
            if (mode == "correction" || mode == "classified"), survey != nil {
                PricoveryFeedView(engineBusy:false,onDownload:{_,_,_,_ in},model:model,onSearch:{},onBack:{})
                    .environmentObject(ledger)
                    .overlay(alignment:.topTrailing) {
                        if detachedRefresh {
                            let paired=model.clips.first(where:{ !$0.isImage && $0.postLink==video(2).postLink })
                            let unrelated=model.clips.first(where:{ $0.isImage && $0.postLink=="https://snapshot.fixture.test/watch?v=other" })
                            let suppressed=model.pages.contains(where:{ $0.isImage && $0.postLink==photo(1).postLink })
                            Text(paired != nil && model.players[paired!.id] != nil && unrelated != nil && model.images[unrelated!.id] != nil && !suppressed ? "PASS detached exact pair refresh" : "Checking detached exact pair").font(.caption).background(.black)
                        } else if let current = model.clips.first, !current.isImage, current.evidencePath == "Explicit thumbnail → verified full video" {
                            let rule = SitePrivacy.rules(entry,model.profileID).continuation
                            let manual = rule?.manualPairEvidence?.contains(where:{ !$0.sharedIdentity }) == true
                            let otherProfile = SitePrivacy.rules(entry,UUID()).continuation?.manualPairEvidence == nil
                            let otherSource = SitePrivacy.rules(URL(string:entry.absoluteString+"?category=other")!,model.profileID).continuation?.manualPairEvidence == nil
                            let playing = model.players[current.id]?.timeControlStatus == .playing
                            VStack {
                                Text(model.browserURL == nil && manual && otherProfile && otherSource && playing ? "Manual correction playing without navigation" : "Checking correction").font(.caption).background(.black)
                                if mode=="correction" && playing {
                                    Button("Refresh exact fixture") {
                                        detachedRefresh=true
                                        var poster=photo(1);poster.mediaEvidence=true
                                        let freshPoster=PricoveryClip(url:poster.url+"?token=fresh",title:poster.title,thumbnail:nil,kind:"image",accountSource:entry.absoluteString,mediaEvidence:true,postLink:poster.postLink)
                                        let freshVideo=PricoveryClip(url:video(2).url+"?token=fresh",title:"Fresh video",thumbnail:nil,kind:"directVideo",accountSource:entry.absoluteString,postLink:video(2).postLink)
                                        let other=PricoveryClip(url:poster.url+"?token=fresh",title:"Real other photo",thumbnail:nil,kind:"image",accountSource:entry.absoluteString,mediaEvidence:true,postLink:"https://snapshot.fixture.test/watch?v=other")
                                        UserDefaults.standard.set(false,forKey:"pricovery.hideSeen")
                                        model.uiExactPairRefresh([freshPoster,freshVideo,other])
                                    }.buttonStyle(.borderedProminent).accessibilityIdentifier("pair.refreshExact")
                                }
                            }
                        }
                    }
            } else if let survey, result.isEmpty {
                if mode == "baseline" {
                    BaselineFeedReview(report:survey,profile:model.profileID,useSession:false,replace:false,finish:{ _,_,_,_,_ in result = "Baseline taught without second modal" },demonstrate:{ _,_,_,_,_,_ in result = "Navigation occurred" })
                } else {
                    PricoveryFeedReview(report:survey,profile:model.profileID,useSession:false,replace:false,finish:{ _,batch,_,_,_ in
                        result = batch.confirmedPairs.isEmpty ? "Teach without pairs" :
                            batch.confirmedThumbnailGroup == nil ? "Manual pair confirmed" : "Paired relationship confirmed"
                        return nil
                    },demonstrate:{ _,_,_,_,_,_ in result = "Navigation occurred" })
                }
            } else { Text(result.isEmpty ? "Loading fixture" : result) }
        }
        .environmentObject(model)
        .environmentObject(ledger)
        .environment(\.snapshotPairVerifier,{ player,url in
            guard url.host == "127.0.0.1" else { return .failed }
            return await player.checkItem(AVPlayerItem(url:url),seconds:6,keep:true)
        })
        .task {
            guard survey == nil else { return }
            UserDefaults.standard.set(false,forKey:"pricovery.continuous")
            UserDefaults.standard.set(true,forKey:"pricovery.muted")
            model.createProfile("Synthetic pairing fixture")
            model.addSource(entry)
            model.library=ledger
            ledger.sync(model.profiles,current:model.profileID)
            // The local listing deliberately reorders on a second request.
            // Pairing must use this initially fetched order, not another listing.
            let request = URL(string:local+"feed?run="+UUID().uuidString)!
            guard let (data,_) = try? await URLSession.shared.data(from:request),
                  let order = try? JSONDecoder().decode([Int].self,from:data),order == [1,2] else {
                result = "Unexpected listing reload";return
            }
            var report = FeedSurvey(entry:entry,page:entry,mode:.automatic,preferred:URL(string:photo(order[0]).url))
            report.samples = (order.map(photo)+order.map(video)).map { .init(clip:$0,page:entry,method:nil,playing:false) }
            if mode == "correction" {
                model.clips = [photo(1),video(1),video(2),photo(2)]
                model.selected = photo(1).id
                if let payload = await model.loadImage(photo(1)) { model.images[photo(1).id] = payload }
            } else if mode == "classified" {
                model.clips = [video(1),video(2),photo(2)]
                model.selected = video(1).id
            }
            survey = report
        }
    }
}

@MainActor private struct DebugFixture:View {
    @State private var mode=YouTubePatchMode.off
    var body:some View {
        NavigationStack { AdvancedSettingsView(youtubePatchMode:$mode,isRunning:false,onReinstallPackages:{}) }
    }
}
