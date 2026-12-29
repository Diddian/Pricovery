    func run() async {
        setbuf(stdout,nil)
        let local = "http://127.0.0.1:PROBEPORT/"
        let owner=URL(string:"https://refill.fixture.test/feed")!
        model.createProfile("Synthetic refill QA")
        let profile=model.profileID
        let ledger=PricoveryBookmarks();model.library=ledger;ledger.sync(model.profiles,current:profile)
        let demo=PricoveryClip(url:local+"demo.mp4",title:"",thumbnail:nil,kind:"directVideo",accountSource:owner.absoluteString)
        guard model.rememberLesson(owner,session:false,demonstration:PricoveryTeachingIdentity.keys(demo))==owner else {finish("FAIL source registration");return}
        var rule=SitePrivacy.Rules();var plan=FeedContinuation();plan.direction = .down;rule.continuation=plan
        guard SitePrivacy.save(rule,owner,profile) else {finish("FAIL save lesson");return}
        UserDefaults.standard.set(true,forKey:PricoveryDebugToastPreference.defaultsKey)
        let html="""
        <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
        <main role="feed" id="feed" style="height:500px;overflow-y:scroll;width:100%">
        <section style="height:15000px"><article id="card" style="position:sticky;top:0"></article></section></main>
        <script>
        const f=document.getElementById('feed'),c=document.getElementById('card');let turn=0,timer=false;
        function render(){let rows=turn===0?[1,2,3,4,5]:turn===1?[6,7,8,9]:turn===2?[10,11,12,13]:[14,15,16];
        c.innerHTML=rows.map(i=>'<video width="144" height="256" data-src="http://127.0.0.1:PROBEPORT/'+i+'.mp4" muted></video>').join('');}
        render();f.addEventListener('scroll',()=>{if(timer||turn>=3)return;timer=true;setTimeout(()=>{turn++;render();timer=false;},160);});
        </script>
        """
        model.setEnabled(true)
        let scanner=await model.fixtureInitialFive(owner,profile:profile,html:html)
        await expect("exact five real AVPlayer-admitted videos before retained cursor",seconds:45){
            model.clips.filter{ $0.accountSource==owner.absoluteString && model.players[$0.id] != nil }.count==5
            && model.pages.filter{$0.accountSource==owner.absoluteString}.count==5
        }
        model.fixtureAttach(owner,scanner:scanner)
        try? await Task.sleep(nanoseconds:1_500_000_000)
        guard model.pages.count==5, !model.refilling, model.scanToast?.contains("above threshold")==true,
              model.scanToast?.contains("Playable 4 / threshold 3")==true else {finish("FAIL four remaining must not trigger: "+String(describing:model.scanToast));return}
        print("PASS first playable current, four ready remain, no refill")
        let second=model.clips[1];model.jump(second.id)
        await expect("three remaining starts exactly one source attempt",seconds:10){
            (model.activity[owner.absoluteString]?.refillAttempts ?? 0)>=1
            && Diagnostics.events.contains{$0.0.hasSuffix(".refill.running") && $0.1==3}
        }
        await expect("real new media after first scroll, no duplicate",seconds:45){
            model.pages.filter{$0.accountSource==owner.absoluteString}.count>=9
                && (model.activity[owner.absoluteString]?.counts[.playable] ?? 0)>5
        }
        for expected in [13,16] {
            for _ in 0..<4 {
                if let newest=model.clips.last(where:{$0.accountSource==owner.absoluteString && model.players[$0.id] != nil}) {model.jump(newest.id)}
                try? await Task.sleep(nanoseconds:800_000_000)
                if model.pages.count>=expected {break}
            }
            await expect("continuous real retained cursor to \(expected) distinct media",seconds:45){
                Set(model.pages.filter{$0.accountSource==owner.absoluteString}.map(\.stableKey)).count>=expected
            }
        }
        let rows=model.pages.filter{$0.accountSource==owner.absoluteString}
        guard rows.count==16,Set(rows.map(\.stableKey)).count==16 else {finish("FAIL source duplicate or missing");return}
        guard (model.activity[owner.absoluteString]?.counts[.scroll] ?? 0)>=3 else {finish("FAIL actual WKWebView movement");return}
        if let latest=model.clips.last(where:{$0.accountSource==owner.absoluteString}) {model.jump(latest.id)}
        await expect("explicit observed stop, not confirmed exhaustion from DOM inactivity",seconds:75) {
            guard let phase=model.activity[owner.absoluteString]?.refillPhase else{return false}
            return [.noSafeAdvance,.stalled,.duplicate].contains(phase) && !model.refilling
        }
        guard model.activity[owner.absoluteString]?.counts[.exhausted] == nil,
              !((model.scanToast ?? "").contains("fixture.test")), !((model.scanToast ?? "").contains("127.0.0.1")) else {finish("FAIL false exhaustion or private diagnostic disclosure");return}
        model.setEnabled(false);finish("PASS")
    }
}
@MainActor private extension PricoveryFeedModel {
    func fixtureInitialFive(_ owner:URL,profile:UUID,html:String) async -> PortraitScanner {
        let scanner=newScanner(owner)
        let rows=await scanner.begin(owner,profile:profile,signedIn:false,onGate:{}){ web,url in web.loadHTMLString(html,baseURL:url) }
        append(rows.map{row in var item=row;item.accountSource=owner.absoluteString;return item})
        return scanner
    }
    func fixtureAttach(_ owner:URL,scanner:PortraitScanner) {retainCursor(scanner,for:owner);pump()}
}
