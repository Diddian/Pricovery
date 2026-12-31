// Appended to the existing one-file disposable UI16 fixture after production source.
@MainActor private struct ListFixture: View {
    @State private var libraryPosition=PricoveryLibraryPosition()
    enum Section: Hashable { case profiles, history, sources }
    let local: String
    @StateObject private var model = PricoveryFeedModel()
    @StateObject private var ledger = PricoveryBookmarks()
    @State private var section = Section.profiles
    @State private var started = false
    @State private var target: UUID?
    @State private var survivor: UUID?
    @State private var reload = false
    @State private var browse: URL?
    @State private var teach: URL?
    private var state: String {
        guard let target, let survivor else { return "Seeding lists" }
        if !model.profiles.contains(where:{ $0.id == target }) {
            let folder=URL.applicationSupportDirectory.appendingPathComponent("PricoveryBookmarks",isDirectory:true)
            let cleared = !FileManager.default.fileExists(atPath:folder.appendingPathComponent("groups-"+target.uuidString+".json").path) &&
                !FileManager.default.fileExists(atPath:folder.appendingPathComponent(target.uuidString+".json").path)
            return model.profileID != target && model.defaultProfile != target && model.profiles.contains(where:{ $0.id == survivor }) &&
                !model.cleaningProfiles && model.pendingProfileDeletions.isEmpty && ledger.owner != target && cleared ? "PASS synthetic profile deleted and fallback safe" : "Profile cleanup pending"
        }
        guard let profile=model.profiles.first(where:{ $0.id == target }) else { return "Missing fixture" }
        let source=profile.sources.first
        let history=ledger.collections.history.map(\.title).sorted().joined(separator:",")
        let keptLike=ledger.collections.likes.contains(where:{ $0.title == "List history one" })
        let fields = [
            "preferred=" + profile.preferredTags.sorted().joined(separator:","),
            "learned=" + String(profile.learnedTags["learnedfixture"] != nil),
            "history=" + history, "like=" + String(keptLike),
            "source=" + (source?.url ?? "none"), "session=" + String(source?.useSession == true),
            "taught=" + String(source?.taughtFeed == true), "sources=" + String(profile.sources.count)
        ]
        return fields.joined(separator:" | ")
    }
    var body: some View {
        VStack(spacing:0) {
            Text(state).font(.caption2).lineLimit(2).accessibilityIdentifier("lists.state")
            TabView(selection:$section) {
                PricoveryProfileSheet(model:model,reload:$reload,browse:$browse,teach:$teach,closePanel:{},teachSaved:{ teach = $0 }).tabItem { Label("Fixture Profiles",systemImage:"person.crop.circle") }.tag(Section.profiles)
                NavigationStack { PricoveryBookmarkList(onPlayLiked:{_,_ in},position:$libraryPosition).navigationTitle("Fixture History") }
                    .tabItem { Label("Fixture History",systemImage:"clock") }.tag(Section.history)
                DiscoverOptions(model:model,panel:.order,reload:$reload,browse:$browse,teach:$teach,teachSaved:{ teach = $0 })
                    .tabItem { Label("Fixture Sources",systemImage:"globe") }.tag(Section.sources)
            }
        }.environmentObject(model).environmentObject(ledger)
            .task {
                guard !started else { return }; started=true
                UserDefaults.standard.set(false,forKey:"pricovery.continuous")
                UserDefaults.standard.set(true,forKey:"pricovery.learning")
                model.createProfile("List survivor"); survivor=model.profileID
                model.addInterest("survivorinterest")
                model.createProfile("List target"); target=model.profileID
                model.library=ledger;ledger.sync(model.profiles,current:model.profileID)
                model.setDefault(true)
                model.addInterest("preferredone"); model.addInterest("preferredtwo")
                let a=PricoveryClip(url:local+"1.mp4",title:"List history one",thumbnail:local+"1.png",kind:"directVideo")
                let b=PricoveryClip(url:local+"2.mp4",title:"List history two",thumbnail:local+"2.png",kind:"directVideo")
                ledger.markViewed(a,profile:model.profileID,actual:URL(string:a.url))
                ledger.markViewed(b,profile:model.profileID,actual:URL(string:b.url))
                _=ledger.setLike(a,profile:model.profileID,actual:URL(string:a.url),liked:true)
                let learned=PricoveryClip(url:local+"2.mp4?learned=1",title:"",thumbnail:nil,kind:"directVideo",tags:["learnedfixture"])
                model.clips=[learned];model.selected=learned.id;model.feedback(learned,delta:3)
                let source=URL(string:"https://source-list.fixture.test/original")!
                model.addSource(source)
                _=model.rememberLesson(source,session:true,demonstration:["synthetic-demo"])
                model.addSource(URL(string:"https://duplicate-list.fixture.test/reserved")!)
            }
    }
}
