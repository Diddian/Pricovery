// Real production source refresh, WebKit discovery, validator and mixed pager.
// Local generated videos only. Every fresh fetch returns a distinct batch.
@MainActor private struct Hot18RefillFixture:View {
    @StateObject private var model=PricoveryFeedModel()
    @StateObject private var ledger=PricoveryBookmarks()
    @State private var started=false
    @State private var showFeed=false
    @State private var result="Preparing two local source feeds"
    @State private var visits=[String:Int]()
    let local:String
    private let a=URL(string:"https://hot18-a.fixture.test/feed")!,b=URL(string:"https://hot18-b.fixture.test/feed")!
    private var owners:[URL] {[a,b]}
    private func ready(_ source:URL)->[PricoveryClip] {model.uiValidated(source)}
    private func wait(_ seconds:Int,_ test:()->Bool) async -> Bool { for _ in 0..<(seconds*10) { if test(){return true};try? await Task.sleep(nanoseconds:100_000_000) };return false }
    private func fail(_ reason:String) {result="FAIL \(reason) visits \(visits) counts \(owners.map{ready($0).count})";print(result)}
    private func page(_ url:URL)->String {
        let owner=url.absoluteString,visit=visits[owner,default:0]+1;visits[owner]=visit
        let code=url==a ? "a":"b"
        let rows=(1...6).map { i in "<video width=\"144\" height=\"256\" data-src=\"\(local)\(i).mp4?source=\(code)&amp;batch=\(visit)\" muted></video>" }.joined()
        return "<!doctype html><meta name='viewport' content='width=device-width'><main role='feed'><article>\(rows)</article></main>"
    }
    var body:some View {
        Group { if showFeed { PricoveryFeedView(engineBusy:false,onDownload:{_,_ in},model:model,onSearch:{},onBack:{}).environmentObject(ledger) } else { Color.black } }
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
        guard await wait(60,{owners.allSatisfy{ready($0).count>=6} && !model.loading}),let selected=model.selected,
              let clip=model.clips.first(where:{$0.id==selected}),let raw=clip.accountSource,let current=URL(string:raw),ready(current).count>=6 else {fail("initial actual two sources");return}
        guard model.uiWindow(current).playable>=5,owners.allSatisfy({visits[$0.absoluteString]==1}) else {fail("above fifth-last threshold early refresh");return}
        showFeed=true;result="READY initial two sources; current has five ahead"
    }
    private func advance() {
        guard let current=model.pages.first(where:{$0.id==model.selected}),let raw=current.accountSource,let source=URL(string:raw) else {fail("selected source");return}
        let rows=ready(source);guard let i=rows.firstIndex(where:{$0.id==current.id}),rows.indices.contains(i+1) else {fail("next source item");return}
        let next=rows[i+1].id,old=Set(model.pages.map(\.stableKey)),profile=model.profileID
        model.jump(next)
        Task { @MainActor in
            guard await wait(30,{owners.allSatisfy{visits[$0.absoluteString,default:0]>=2}}),model.selected==next,model.profileID==profile else {fail("same source fifth-last fresh round or selection lost");return}
            // Actual AV validation must publish new cards; prior queue remains present.
            guard await wait(35,{model.uiValidated(source).contains(where:{!old.contains($0.stableKey)})}),model.selected==next else {fail("queued but no actual playable appended");return}
            let keys=model.pages.map(\.stableKey)
            guard Set(keys).count==keys.count,old.isSubset(of:Set(keys)),model.uiWindow(source).playable>=4 else {fail("append dedup or existing queue lost");return}
            // Repeated same-source advancement, preserving selected and old items.
            if let last=ready(source).last {model.jump(last.id)}
            guard await wait(35,{owners.contains{visits[$0.absoluteString,default:0]>=3}}),model.profileID==profile else {fail("repeated fresh round");return}
            result="READY appended actual playable; repeated mixed-source refresh"
        }
    }
    private func reset() {
        let old=Set(model.pages.map(\.stableKey)),profile=model.profileID,oldGeneration=model.uiGeneration
        model.refresh(busy:false,manual:true)
        guard model.pages.isEmpty,model.selected==nil,model.uiGeneration != oldGeneration,model.profileID==profile else {fail("manual reset not immediate");return}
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
