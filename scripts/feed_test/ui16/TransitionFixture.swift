@MainActor private final class FrameClock: NSObject {
    private var link: CADisplayLink?
    private var last: CFTimeInterval?
    var gaps = [Double]()
    func start() { gaps=[];last=nil;link=CADisplayLink(target:self,selector:#selector(tick));link?.add(to:.main,forMode:.common) }
    @objc private func tick(_ value:CADisplayLink) {
        if let last { gaps.append((value.timestamp-last)*1000) }
        last=value.timestamp
    }
    func stop() { link?.invalidate();link=nil }
}

@MainActor private struct TransitionRendered: View {
    @ObservedObject var model:PricoveryFeedModel
    var body:some View {
        Group {
            if let id=model.selected {
                if let image=model.images[id] { Image(uiImage:image.preview).resizable().scaledToFit() }
                else if let player=model.players[id] { PricoveryPlayerSurface(player:player,tap:{},hold:{_ in}) }
            }
        }
    }
}

@MainActor private struct TransitionFixture: View {
    @State private var drawn: PricoveryFeedModel?
    @State private var status = "Preparing video and photo"
    let local: String
    var body: some View {
        VStack {
            if let model=drawn { TransitionRendered(model:model) }
            Text(status).font(.caption).accessibilityIdentifier("transition.result")
        }.task { await run() }
    }
    private func ready(_ body:()->Bool) async -> Bool {
        for _ in 0..<90 {
            if body(){return true}
            try? await Task.sleep(nanoseconds:50_000_000)
        }
        return false
    }
    private func run() async {
        var metrics=[String:Any]()
        for baseline in [true,false] {
            var times=[Double](),gaps=[Double](),photoLatency=[Double](),warmBack=0
            let model=PricoveryFeedModel()
            model.createProfile(baseline ? "Baseline transition" : "Candidate transition")
            model.fixtureSetTransitionEnabled()
            let v1=PricoveryClip(url:local+"1.mp4",title:"Video A",thumbnail:nil,kind:"directVideo")
            let photo=PricoveryClip(url:local+"1.png",title:"Photo",thumbnail:nil,kind:"image")
            let v2=PricoveryClip(url:local+"2.mp4",title:"Video B",thumbnail:nil,kind:"directVideo")
            model.clips=[v1,photo,v2]
            guard let image=await model.loadImage(photo) else {status="FAIL image";return}
            model.images[photo.id]=image
            model.players[v1.id]=AVPlayer(url:URL(string:v1.url)!)
            model.players[v2.id]=AVPlayer(url:URL(string:v2.url)!)
            drawn=model
            func move(_ clip:PricoveryClip) {
                model.selected=clip.id
                let t=ProcessInfo.processInfo.systemUptime
                if baseline { model.fixtureActivateBaseline(clip.id) } else { model.activate(clip.id) }
                times.append((ProcessInfo.processInfo.systemUptime-t)*1000)
            }
            let clock=FrameClock()
            move(v1)
            guard await ready({model.players[v1.id]?.timeControlStatus == .playing}) else {status="FAIL first video";return}
            clock.start()
            for clip in [photo,v2,photo,v1,photo,v2,photo,v1] {
                let prior=model.selected, began=ProcessInfo.processInfo.systemUptime
                move(clip)
                if clip.isImage {
                    if let id=prior, model.players[id]?.rate ?? 0 != 0 {status="FAIL playback under photo";return}
                    guard await ready({model.images[clip.id] != nil}) else {status="FAIL photo not visible";return}
                    photoLatency.append((ProcessInfo.processInfo.systemUptime-began)*1000)
                    if model.players[v1.id] != nil && model.players[v2.id] != nil {warmBack+=1}
                    try? await Task.sleep(nanoseconds:150_000_000)
                } else {
                    guard await ready({model.players[clip.id]?.timeControlStatus == .playing}) else {status="FAIL resumed video";return}
                    try? await Task.sleep(nanoseconds:150_000_000)
                }
                guard model.selected==clip.id else {status="FAIL selection jumped";return}
            }
            clock.stop();gaps=clock.gaps
            model.setEnabled(false)
            let sorted=times.dropFirst().sorted(), gapSorted=gaps.sorted()
            metrics[baseline ? "B15" : "B16"]=["activation_ms":Array(sorted),"max_ms":sorted.last ?? 0,"frame_gap_p95_ms":gapSorted.isEmpty ? 0 : gapSorted[Int(Double(gapSorted.count-1)*0.95)],"max_frame_gap_ms":gapSorted.last ?? 0,"gaps_over_34ms":gaps.filter{$0>34}.count,"frame_samples":gaps.count,"warm_both_videos_photo":warmBack,"photo_visible_ms":photoLatency]
        }
        if let raw=try? JSONSerialization.data(withJSONObject:metrics,options:[.sortedKeys]), let json=String(data:raw,encoding:.utf8) {
            try? raw.write(to:URL.documentsDirectory.appendingPathComponent("transition.json"))
            status="PASS native transition "+json
        } else {status="FAIL metrics"}
    }
}
