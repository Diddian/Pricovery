// Real production source refresh, WebKit discovery, validator and mixed pager.
// Local generated videos only. Every fresh fetch returns a distinct batch.
@MainActor private struct Hot18RefillFixture:View {
    @StateObject private var model=PricoveryFeedModel()
    @StateObject private var ledger=PricoveryBookmarks()
    @State private var started=false
    @State private var showFeed=false
    @State private var result="Preparing two local source feeds"
    @State private var visits=[String:Int]()
    @State private var firstRoundKeys: [URL:Set<String>]?
    let local:String
    private let a=URL(string:"https://hot18-a.fixture.test/feed")!,b=URL(string:"https://hot18-b.fixture.test/feed")!
    private var owners:[URL] {[a,b]}
    private func ready(_ source:URL)->[PricoveryClip] {model.uiValidated(source)}
    private func wait(_ seconds:Int,_ test:()->Bool) async -> Bool { for _ in 0..<(seconds*10) { if test(){return true};try? await Task.sleep(nanoseconds:100_000_000) };return false }
    private func fail(_ reason:String) {result="FAIL \(reason) visits \(visits) counts \(owners.map{ready($0).count})";print(result)}
    private func page(_ url:URL)->String {
        let owner=url.absoluteString,visit=visits[owner,default:0]+1;visits[owner]=visit
        if visit == 2, firstRoundKeys == nil {
            firstRoundKeys = Dictionary(uniqueKeysWithValues:owners.map { ($0,Set(ready($0).map(\.stableKey))) })
        }
        let code=url==a ? "a":"b"
        let rows=(1...12).map { i in "<video width=\"144\" height=\"256\" data-src=\"\(local)\((i-1)%6+1).mp4?source=\(code)&amp;batch=\(visit)&amp;slot=\(i)\" muted></video>" }.joined()
        return "<!doctype html><meta name='viewport' content='width=device-width'><main role='feed'><article>\(rows)</article></main>"
    }
    var body:some View {
        Group { if showFeed { PricoveryFeedView(engineBusy:false,onDownload:{_,_,_,_ in},model:model,onSearch:{},onBack:{}).environmentObject(ledger) } else { Color.black } }
        .overlay(alignment:.bottom) {
            VStack {
                if result.hasPrefix("READY initial") { Button("Advance same source") { advance() }.accessibilityIdentifier("hot18.advance").buttonStyle(.borderedProminent) }
                if result.hasPrefix("READY appended") { Button("Refresh entire feed") { reset() }.accessibilityIdentifier("hot18.refresh").buttonStyle(.borderedProminent) }
                Text(result).font(.caption).foregroundStyle(.white).padding(5).background(.black).accessibilityIdentifier("hot18.result")
            }.padding(.bottom,5)
        }.task { guard !started else{return};started=true;await start() }
    }
    private func start() async {
        UserDefaults.standard.set(true,forKey:"pricovery.continuous")
        UserDefaults.standard.set(true,forKey:"pricovery.autoplay")
        UserDefaults.standard.set(true,forKey:"pricovery.muted")
        UserDefaults.standard.set(true,forKey:PricoveryDebugToastPreference.defaultsKey)
        UserDefaults.standard.set(false,forKey:"pricovery.hideSeen")
        model.createProfile("Synthetic hot18 mixed source")
        let profile=model.profileID;model.library=ledger;ledger.sync(model.profiles,current:profile)
        for owner in owners {
            guard model.rememberLesson(owner,session:false,demonstration:[])==owner else {fail("source registration");return}
            var rules=SitePrivacy.Rules();var plan=FeedContinuation();plan.direction = .down;rules.continuation=plan
            guard SitePrivacy.save(rules,owner,profile) else {fail("movement registration");return}
        }
        model.uiSourceLoader { web,url in web.loadHTMLString(page(url),baseURL:url) }
        model.setEnabled(true);model.refresh(busy:false,manual:true)
        guard await wait(60,{owners.allSatisfy{ready($0).count>=11} && !model.loading}),let selected=model.selected,
              let clip=model.clips.first(where:{$0.id==selected}),let raw=clip.accountSource,let current=URL(string:raw),ready(current).count>=11 else {fail("initial actual two sources");return}
        if let before = firstRoundKeys, before[current,default:[]].count > 10 {
            fail("refill started above the tenth-last threshold")
            return
        }
        showFeed=true;result="READY initial two sources, each with at least eleven validated items"
    }
    private func advance() {
        guard let current=model.pages.first(where:{$0.id==model.selected}),let raw=current.accountSource,let source=URL(string:raw) else {fail("selected source");return}
        let profile = model.profileID
        Task { @MainActor in
            for round in 1...3 {
                let prior = round == 1 ? firstRoundKeys ?? currentKeys() : currentKeys()
                let expectedVisits = round + 1
                if round > 1 || firstRoundKeys == nil {
                    let rows = ready(source)
                    guard rows.count >= 10 else { fail("missing tenth-last playable item"); return }
                    model.jump(rows[rows.count - 10].id)
                }
                let anchored = model.selected
                guard await wait(50,{
                    owners.allSatisfy { owner in
                        visits[owner.absoluteString,default:0] >= expectedVisits &&
                            ready(owner).contains(where:{ !prior[owner,default:[]].contains($0.stableKey) })
                    }
                }), model.selected == anchored, model.profileID == profile else {
                    fail("round \(round) did not publish new playable posts for both owners, or moved selection")
                    return
                }
                let keys = model.pages.map(\.stableKey)
                guard Set(keys).count == keys.count, prior.values.allSatisfy({ $0.isSubset(of:Set(keys)) }) else {
                    fail("round \(round) lost prior items or duplicated a post")
                    return
                }
            }
            result="READY appended actual playable in three mixed-source refresh rounds"
        }
    }
    private func currentKeys() -> [URL:Set<String>] {
        Dictionary(uniqueKeysWithValues:owners.map { ($0,Set(ready($0).map(\.stableKey))) })
    }
    private func reset() {
        let old=Set(model.pages.map(\.stableKey)),profile=model.profileID,oldGeneration=model.uiGeneration
        let oldSelection=model.selected
        model.refresh(busy:false,manual:true)
        guard (oldSelection == nil || model.selected == oldSelection),model.uiGeneration != oldGeneration,model.profileID==profile else {fail("manual refresh receipt did not start");return}
        Task { @MainActor in
            guard await wait(40,{model.selected != nil && !model.clips.isEmpty}),let selected=model.selected,model.clips.first?.id==selected,
                  let first=model.clips.first,!old.contains(first.stableKey),model.profileID==profile,model.activeProfile.sources.filter(\.isEnabled).count==2 else {fail("manual reset new top or ownership");return}
            result="PASS hot18 mixed source append and manual reset"
        }
    }
}
@MainActor private extension PricoveryFeedModel {
    func uiSourceLoader(_ loader:@escaping @MainActor (WKWebView,URL)->Void) {sourcePageLoader=loader}
    func uiWindow(_ owner:URL)->FeedRefillWindow {refillWindows()[owner.absoluteString,default:FeedRefillWindow()]}
    func uiValidated(_ owner:URL)->[PricoveryClip] {clips.filter{$0.accountSource==owner.absoluteString && validatedIDs.contains($0.id)}}
    var uiGeneration:UUID {generation}
    func uiExactPairRefresh(_ fresh:[PricoveryClip]) {resetFeed();append(fresh)}
}
