@MainActor private struct ContextFixture: View {
    private enum AppTab { case discover,explore,downloads }
    @StateObject private var feed=PricoveryFeedModel()
    @StateObject private var bookmarks=PricoveryBookmarks()
    @State private var tapeContext:PricoveryTapeContext?
    @State private var explorePosition:PricoveryExplorePosition?
    @State private var libraryPosition=PricoveryLibraryPosition()
    @State private var normalTapesReturnTab:AppTab = .downloads
    @Environment(\.scenePhase) private var scenePhase
    private let isRunning=false,isPackageRunning=false
    @State private var libraryBackSnapshot:UIImage?
    @State private var selectedTab=AppTab.downloads
    @State private var started=false
    let local:String
    var body: some View {
        TabView(selection:tapeTabSelection) {
            Group {
                if let context=tapeContext {
                    PricoveryFeedView(engineBusy:false,onDownload:{_,_,_,_ in},model:context.model,onSearch:{},contextOrigin:context.origin,onBack:returnFromTapes,backSnapshot:context.returnSnapshot,feedbackModel:feed)
                        .id(context.id)
                } else {
                    PricoveryFeedView(engineBusy:false,onDownload:{_,_,_,_ in},model:feed,onSearch:{ selectedTab = .explore },onBack:returnFromTapes,backSnapshot:libraryBackSnapshot)
                }
            }.tabItem{Label("Tapes",systemImage:"play.rectangle")}.tag(AppTab.discover)
            PricoveryExplore(model:feed,position:$explorePosition,engineBusy:false,play:openExploreTapes).tabItem{Label("Explore",systemImage:"square.grid.2x2")}.tag(AppTab.explore)
            NavigationStack { PricoveryBookmarkList(onPlayLiked:openLikedTapes,position:$libraryPosition).navigationTitle("Library") }
                .tabItem{Label("Library",systemImage:"rectangle.stack")}.tag(AppTab.downloads)
        }
        .environmentObject(feed).environmentObject(bookmarks)
        .onChange(of:selectedTab) { _,tab in if tab != .discover { closeTapeContext() } }
        .task {
            guard !started else { return };started=true
            UserDefaults.standard.set(false,forKey:"pricovery.continuous")
            UserDefaults.standard.set(true,forKey:"pricovery.muted")
            feed.createProfile("Context synthetic fixture")
            feed.library=bookmarks
            bookmarks.sync(feed.profiles,current:feed.profileID)
            let one=PricoveryClip(url:local+"1.mp4",title:"Fixture A",thumbnail:local+"1.png",kind:"directVideo",tags:["fixture"])
            let two=PricoveryClip(url:local+"2.mp4",title:"Fixture B",thumbnail:local+"2.png",kind:"directVideo",tags:["fixture"])
            let three=PricoveryClip(url:local+"1.png",title:"Fixture C",thumbnail:nil,kind:"image",tags:["fixture"])
            let more=(4...12).map { n in
                PricoveryClip(url:local+"1.mp4?fixture=\(n)",title:"Fixture \(n)",thumbnail:local+"1.png",kind:"directVideo",tags:["fixture"])
            }
            feed.clips=[one,two,three]+more;feed.selected=one.id
            for clip in [three,two,one] {
                _=bookmarks.setLike(clip,profile:feed.profileID,actual:URL(string:clip.url),liked:true)
            }
        }
    }
    // ROOT_CONTEXT_METHODS
}
