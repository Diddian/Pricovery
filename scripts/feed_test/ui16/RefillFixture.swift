@MainActor private struct RefillFixture: View {
    @StateObject private var model = PricoveryFeedModel()
    @StateObject private var ledger = PricoveryBookmarks()
    @State private var showFeed = false
    @State private var started = false
    @State private var result = "Preparing five actual videos"
    @AppStorage(PricoveryDebugToastPreference.defaultsKey) private var debugEnabled = PricoveryDebugToastPreference.defaultValue
    let local: String
    private let owner = URL(string:"https://refill.fixture.test/feed")!
    private var entries: [PricoveryClip] { model.pages.filter { $0.accountSource == owner.absoluteString } }
    private var ready: [PricoveryClip] { model.clips.filter { $0.accountSource == owner.absoluteString && model.players[$0.id] != nil } }
    private var sourceActivity: SourceActivity? { model.activity[owner.absoluteString] }
    private func wait(_ seconds: Int = 30, _ predicate: () -> Bool) async -> Bool {
        for _ in 0..<(seconds * 10) {
            if predicate() { return true }
            try? await Task.sleep(nanoseconds:100_000_000)
        }
        return false
    }
    private func fail(_ text: String) {
        result = "FAIL " + text
        print(result, String(describing: sourceActivity?.counts), String(describing: sourceActivity?.refillPhase))
    }
    var body: some View {
        Group {
            if showFeed {
                // Real production pager, actual AVPlayer surfaces, actual Debug Toast and ordinary message.
                PricoveryFeedView(engineBusy:false,onDownload:{_,_,_,_ in},model:model,onSearch:{},onBack:{})
                    .environmentObject(model).environmentObject(ledger)
            } else { Color.black }
        }
        .overlay(alignment:.bottom) {
            VStack(spacing:4) {
                if debugEnabled && result.hasPrefix("READY terminal") {
                    Button("Turn Debug Toast off"){ debugEnabled=false }
                        .buttonStyle(.borderedProminent).accessibilityIdentifier("refill.debugOff")
                }
                Text(result).font(.caption.weight(.semibold))
                    .padding(8).foregroundStyle(.white).background(.black.opacity(0.9))
                    .accessibilityIdentifier("refill.result")
                    .allowsHitTesting(false)
            }.padding(.bottom,5)
        }
        .task {
            guard !started else { return };started=true
            await run()
        }
    }
    private func run() async {
        UserDefaults.standard.set(true,forKey:"pricovery.continuous")
        UserDefaults.standard.set(true,forKey:"pricovery.autoplay")
        UserDefaults.standard.set(true,forKey:"pricovery.muted")
        debugEnabled=true
        model.createProfile("Synthetic refill UI fixture")
        let profile=model.profileID
        model.library=ledger;ledger.sync(model.profiles,current:profile)
        let demo=PricoveryClip(url:local+"demo.mp4",title:"",thumbnail:nil,kind:"directVideo",accountSource:owner.absoluteString)
        guard model.rememberLesson(owner,session:false,demonstration:PricoveryTeachingIdentity.keys(demo))==owner
        else {fail("source registration");return}
        var rule=SitePrivacy.Rules();var plan=FeedContinuation();plan.direction = .down;rule.continuation=plan
        guard SitePrivacy.save(rule,owner,profile) else {fail("save movement");return}
        let html="""
        <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
        <main role="feed" id="feed" style="height:500px;overflow-y:scroll;width:100%">
        <section style="height:15000px"><article id="card" style="position:sticky;top:0"></article></section></main>
        <script>
        const f=document.getElementById('feed'),c=document.getElementById('card');let turn=0,timer=false;
        function render(){let rows=turn===0?[1,2,3,4,5]:turn===1?[6,7,8,9]:turn===2?[10,11,12,13]:[14,15,16];
        c.innerHTML=rows.map(i=>'<video width="144" height="256" data-src="\(local)'+i+'.mp4" muted></video>').join('');}
        render();f.addEventListener('scroll',()=>{if(timer||turn>=3)return;timer=true;setTimeout(()=>{turn++;render();timer=false;},160);});
        </script>
        """
        model.setEnabled(true)
        let scanner=await model.uiRefillInitial(owner,profile:profile,html:html)
        guard await wait(45,{self.ready.count==5 && self.entries.count==5}),
              let first=model.selected,model.clips.first?.id==first else {fail("exact initial five AVPlayer admitted videos");return}
        showFeed=true
        try? await Task.sleep(nanoseconds:350_000_000)
        model.uiRefillAttach(owner,scanner:scanner)
        try? await Task.sleep(nanoseconds:1_300_000_000)
        guard entries.count==5, !model.refilling, model.selected==first,
              model.scanToast?.contains("above threshold")==true,
              model.scanToast?.contains("Playable 4 / threshold 3")==true,
              model.players[first]?.timeControlStatus == .playing else {fail("initial threshold or real video");return}
        result="READY five; four remaining; swipe up"
        // XCUI test performs the real pager gesture, not a model-only substitute.
        guard await wait(35,{model.selected != first}) else {fail("real swipe did not change selection");return}
        guard await wait(15,{
            (sourceActivity?.refillAttempts ?? 0)>=1 &&
            Diagnostics.events.contains{ $0.0.hasSuffix(".refill.running") && $0.1==3 }
        }) else {fail("three playable did not trigger an actual source attempt");return}
        guard await wait(45,{entries.count>=9 && (sourceActivity?.counts[.playable] ?? 0)>5})
        else {fail("first real WebKit continuation");return}
        // Subsequent selection uses the same production jump/pager binding. Advance
        // only actual validated cards; never inject candidate URLs into the queue.
        for expected in [13,16] {
            for _ in 0..<4 {
                if let last=ready.last {model.jump(last.id)}
                try? await Task.sleep(nanoseconds:800_000_000)
                if entries.count>=expected {break}
            }
            guard await wait(45,{Set(entries.map(\.stableKey)).count>=expected})
            else {fail("continuous refill to \(expected)");return}
        }
        guard entries.count==16,Set(entries.map(\.stableKey)).count==16,
              (sourceActivity?.counts[.scroll] ?? 0)>=3 else {fail("duplicate or missing actual WebKit scroll");return}
        // Move to the final actually admitted card, giving the normal owner a
        // chance to validate the remaining ordered candidates.
        for _ in 0..<8 {
            if let last=ready.last {model.jump(last.id)}
            if model.selected==entries.last?.id {break}
            try? await Task.sleep(nanoseconds:900_000_000)
        }
        guard model.selected==entries.last?.id else {fail("cannot reach final media");return}
        guard await wait(90,{
            guard let phase=sourceActivity?.refillPhase else{return false}
            return [.noSafeAdvance,.stalled,.duplicate].contains(phase) && !model.refilling && !model.message.isEmpty
        }) else {fail("no actionable terminal reason");return}
        guard sourceActivity?.counts[.exhausted] == nil else {fail("false DOM exhaustion");return}
        guard let diagnostic=model.scanToast, diagnostic.contains("Source "), diagnostic.contains("threshold 3"),
              !diagnostic.contains("fixture.test"), !diagnostic.contains("127.0.0.1") else {fail("terminal debug status/private URL");return}
        let normal=model.message
        result="READY terminal 16 unique; actual 3+ scrolls"
        guard await wait(30,{!debugEnabled}) else {fail("debug switch never turned off");return}
        guard await wait(5,{model.scanToast==nil && model.message==normal}) else {fail("debug off removed normal status");return}
        result="PASS native refill: five → 3 → 9/13/16; terminal reason; debug off preserves status"
        print(result, "normal status:",normal)
    }
}
@MainActor private extension PricoveryFeedModel {
    func uiRefillInitial(_ owner:URL,profile:UUID,html:String) async -> PortraitScanner {
        let scanner=newScanner(owner)
        let rows=await scanner.begin(owner,profile:profile,signedIn:false,onGate:{}){ web,url in web.loadHTMLString(html,baseURL:url) }
        append(rows.map{row in var item=row;item.accountSource=owner.absoluteString;return item})
        return scanner
    }
    func uiRefillAttach(_ owner:URL,scanner:PortraitScanner) {retainCursor(scanner,for:owner);pump()}
}
