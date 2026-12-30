@MainActor private struct MediaFixture: View {
    @StateObject private var model = PricoveryFeedModel()
    @StateObject private var ledger = PricoveryBookmarks()
    @State private var downloaded = "None"
    @State private var started = false
    let local: String
    var body: some View {
        PricoveryFeedView(engineBusy:false,onDownload:{ url,image,_,_ in
            downloaded = (image ? "Photo " : "Video ") + (URL(string:url)?.lastPathComponent ?? "")
        },model:model,onSearch:{},onBack:{})
        .environmentObject(ledger)
        .overlay(alignment:.top) {
            TimelineView(.periodic(from: .now, by: 0.15)) { _ in
                let current = model.clips.first(where: { $0.id == model.selected })
                let player = current.flatMap { model.players[$0.id] }
                let state = player.map { ($0.timeControlStatus == .playing ? "Playing" : "Paused") + ($0.isMuted ? " muted" : " audible") } ?? (current.map { model.images[$0.id] != nil ? "Photo ready" : "Loading" } ?? "Loading")
                VStack(spacing:2) {
                    Text(state).accessibilityIdentifier("media.state")
                    Text(downloaded).accessibilityIdentifier("media.download")
                    Text(current.map { ledger.isLiked($0,profile:model.profileID) ? "Liked" : "Not liked" } ?? "No selection")
                        .accessibilityIdentifier("media.like")
                    Text(current?.id ?? "None").accessibilityIdentifier("media.identity")
                }.font(.caption2).foregroundStyle(.white).padding(2).background(.black.opacity(0.7)).padding(.top,58).allowsHitTesting(false)
            }
        }
        .task {
            guard !started else { return }; started=true
            UserDefaults.standard.set(false,forKey:"pricovery.continuous")
            UserDefaults.standard.set(false,forKey:"pricovery.autoplay")
            model.createProfile("Media synthetic fixture")
            model.library=ledger
            ledger.sync(model.profiles,current:model.profileID)
            let video=PricoveryClip(url:local+"1-audio.mp4",title:"Fixture Publisher - Native video",thumbnail:local+"1.png",kind:"directVideo",tags:["synthetic"],creator:"Local creator",caption:"Fixture Publisher: A long synthetic caption for testing inline expansion.",siteLabel:"Fixture Publisher")
            let photo=PricoveryClip(url:local+"2.png",title:"Fixture Publisher - Native photo",thumbnail:nil,kind:"image",tags:["synthetic"],siteLabel:"Fixture Publisher")
            let silent=PricoveryClip(url:local+"2.mp4",title:"Fixture Publisher - Silent video",thumbnail:local+"2.png",kind:"directVideo",tags:["synthetic"],siteLabel:"Fixture Publisher")
            model.clips=[video,photo,silent]
            model.selected=video.id
            if let image=await model.loadImage(photo) { model.images[photo.id]=image }
        }
    }
}
