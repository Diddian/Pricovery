    func run() async {
        setbuf(stdout,nil)
        let local = "http://127.0.0.1:PROBEPORT/"
        let origin = URL(string:"https://source.fixture.test/feed")!
        model.createProfile("Synthetic QA")
        let profile=model.profileID
        let ledger=PricoveryBookmarks();model.library=ledger;ledger.sync(model.profiles,current:profile)
        let demo=PricoveryClip(url:local+"1.mp4",title:"",thumbnail:nil,kind:"directVideo",accountSource:origin.absoluteString)
        let hashes=PricoveryTeachingIdentity.keys(demo)
        guard model.rememberLesson(origin,session:false,demonstration:hashes)==origin else { finish("FAIL source registration");return }
        var rules=SitePrivacy.Rules();var plan=FeedContinuation();plan.direction = .down;rules.continuation=plan
        guard SitePrivacy.save(rules,origin,profile) else { finish("FAIL save movement");return }
        let html="""
        <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
        <main role="feed" id="feed" style="height:500px;overflow-y:scroll;width:100%">
        <section id="space" style="height:5000px"><article id="card" style="position:sticky;top:0"></article></section></main>
        <script>
        const f=document.getElementById('feed'),c=document.getElementById('card');let turn=0,timer=false;
        function render(){let start=1+turn*2;c.innerHTML=[start,start+1].filter(i=>i<=16).map(i=>'<video width="144" height="256" data-src="http://127.0.0.1:PROBEPORT/'+i+'.mp4" muted></video>').join('');}
        render();f.addEventListener('scroll',()=>{if(timer||turn>=7)return;timer=true;setTimeout(()=>{turn++;render();timer=false;},160);});
        </script>
        """
        model.setEnabled(true)
        let began=ProcessInfo.processInfo.systemUptime
        let arrival=Task { @MainActor in await model.fixtureArrival(origin,profile:profile,html:html) }
        await expect("first actual playable video while source progresses",seconds:45){ model.clips.contains{ $0.accountSource==origin.absoluteString && model.players[$0.id] != nil } }
        print("FIRST_PLAYABLE_MS",Int((ProcessInfo.processInfo.systemUptime-began)*1000))
        guard let first=model.clips.first, first.url != demo.url else { finish("FAIL demonstration imported");return }
        _ = await arrival.value
        await expect("first continuous unseen batch",seconds:45){ model.pages.filter{$0.accountSource==origin.absoluteString}.count>=5 }
        for _ in 0..<4 {
            let current = model.clips.filter { $0.accountSource==origin.absoluteString }
            if let next=current.last { model.jump(next.id) }
            try? await Task.sleep(nanoseconds:1_200_000_000)
        }
        await expect("subsequent source refill, at least nine unique candidates",seconds:45){ Set(model.pages.filter{$0.accountSource==origin.absoluteString}.map(\.stableKey)).count>=9 }
        let items=model.pages.filter{$0.accountSource==origin.absoluteString}
        let ids=Set(items.map(\.stableKey));guard ids.count==items.count,!ids.contains(demo.stableKey) else { finish("FAIL duplicate/demo");return }
        let activity=model.activity[origin.absoluteString]
        guard (activity?.counts[.scroll] ?? 0)>=3, (activity?.counts[.advanceAttempt] ?? 0)>=3 else { finish("FAIL recorded actual movement "+String(describing:activity?.counts));return }
        print("PASS actual WKWebView retained cursor, 3+ scrolls, real AV playback, distinct refill count",ids.count)
        let poster=PricoveryClip(url:"https://cards.fixture.test/shared.jpg",title:"",thumbnail:nil,kind:"image",postLink:"https://cards.fixture.test/watch?v=one")
        let full=PricoveryClip(url:"https://cards.fixture.test/watch?v=one",title:"",thumbnail:nil,mediaEvidence:true,linkedVideo:true,postLink:"https://cards.fixture.test/watch?v=one")
        let unrelated=PricoveryClip(url:"https://cards.fixture.test/watch?v=two",title:"",thumbnail:nil,mediaEvidence:true,linkedVideo:true,postLink:"https://cards.fixture.test/watch?v=two")
        let cardOwner=URL(string:"https://cards.fixture.test/feed")!
        let actual=URL(string:local+"15.mp4")!
        let playback=PricoverySamplePlayer()
        let result=await playback.checkItem(AVPlayerItem(url:actual),seconds:6,keep:true)
        guard result == .video, let pair=FeedPairPolicy.match(poster:poster,video:full,actual:actual,entry:cardOwner),FeedPairPolicy.match(poster:poster,video:unrelated,actual:actual,entry:cardOwner)==nil else {finish("FAIL verified pair/other post");return}
        var cardPlan=FeedContinuation.pattern(pair.0);cardPlan.thumbnailGroup=pair.1;cardPlan.explicitThumbnailPair=true
        var cardRules=SitePrivacy.Rules();cardRules.continuation=cardPlan
        guard SitePrivacy.save(cardRules,cardOwner,profile) else {finish("FAIL save pair rule");return}
        let scanner=PortraitScanner();scanner.taughtReplay=true
        let linked=await scanner.begin(cardOwner,profile:profile,signedIn:false,onGate:{}){web,url in
            web.loadHTMLString("""
            <!doctype html><main><article><a href='/watch?v=one'><img data-src='/shared.jpg' width='320' height='560'></a></article>
            <article><a href='/watch?v=two'><img data-src='/shared.jpg' width='320' height='560'></a></article>
            <article><a href='/real.jpg'><img data-src='/real.jpg' width='320' height='560'></a></article></main>
            """,baseURL:url)
        }
        scanner.close();playback.reset()
        let paired=linked.filter { $0.linkedVideo == true }
        guard paired.count==2, Set(paired.map(\.stableKey)).count==2, linked.contains(where:{$0.isImage && $0.url.hasSuffix("/real.jpg")}) else {finish("FAIL shared poster/real photo "+String(describing:linked.map{[$0.url,$0.evidencePath ?? ""]}));return}
        print("PASS native WebKit pair rule: same thumbnail, two distinct full posts, true photo preserved, unrelated video denied")
        let staticOwner=URL(string:"https://static.fixture.test/feed")!
        let staticScanner=PortraitScanner();staticScanner.taughtReplay=true
        var events=[FeedEvent]();staticScanner.observe={e,_ in events.append(e)}
        _ = await staticScanner.begin(staticOwner,profile:profile,signedIn:false,onGate:{}){web,url in web.loadHTMLString("<main><p>Nothing else</p></main>",baseURL:url)}
        _ = await staticScanner.more(profile:profile,onGate:{})
        guard events.contains(.noSafeAdvance),!events.contains(.exhausted),!events.contains(.noMatch),!staticScanner.canAdvance else {finish("FAIL static false exhaustion "+String(describing:events));return}
        print("PASS static actual WKWebView, no safe advance vs false exhaustion")
        model.addSource(cardOwner)
        for i in 1...4 { let url="https://cards.fixture.test/watch?v=\(i)";model.fixtureStoreWarm(PricoveryClip(url:url,title:"",thumbnail:nil,accountSource:cardOwner.absoluteString,mediaEvidence:true,linkedVideo:true,postLink:url)) }
        guard model.fixtureWarmCount(cardOwner)==3 else {finish("FAIL warm cap");return}
        let old=model.profileID;model.createProfile("Separate");guard model.fixtureWarmCount(cardOwner)==0 else {finish("FAIL warm profile scope");return}
        model.selectProfile(old);guard model.fixtureWarmCount(cardOwner)==3,let source=model.activeProfile.sources.first(where:{$0.url==cardOwner.absoluteString}) else {finish("FAIL warm restore scope");return}
        model.setSourceEnabled(false,source:source);guard model.fixtureWarmCount(cardOwner)==0 else {finish("FAIL disable invalidation");return}
        let count=model.pages.count;try? await Task.sleep(nanoseconds:700_000_000);guard model.pages.count==count else {finish("FAIL stale cancellation");return}
        print("PASS same-source metadata cache cap3, per-profile isolation, disable invalidation, stale generation")
        model.setEnabled(false);finish("PASS")
    }
}
@MainActor private extension PricoveryFeedModel {
    func fixtureArrival(_ owner:URL,profile:UUID,html:String) async -> Bool { await startTaughtArrival(owner,profile:profile,token:generation,load:{web,url in web.loadHTMLString(html,baseURL:url)}) }
    func fixtureStoreWarm(_ clip:PricoveryClip) { warmItem(clip) }
    func fixtureWarmCount(_ url:URL)->Int { warmCache()[PricoveryBookmarks.fingerprint(url.absoluteString)]?.count ?? 0 }
}
