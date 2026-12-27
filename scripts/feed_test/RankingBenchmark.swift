import Foundation
// Compare equivalent uncached and cached ranking on identical 180-candidate windows.
// Each round changes one tag weight. Assert identical ordering, including ties.
private func baseline(_ clips: [PricoveryClip], _ profile: PricoveryProfile) -> [PricoveryClip] {
    func interestScore(_ clip: PricoveryClip) -> Int {
        let tags = Set(clip.interestTags)
        let explicit = profile.preferredTags.reduce(0) { total, tag in
            total + ((tags.contains(tag) || clip.topicTitle.contains(tag)) ? 10 : 0)
        }
        return explicit + tags.reduce(0) { $0 + (profile.learnedTags[$1] ?? 0) }
    }
    let scores = clips.map(interestScore)
    return clips.enumerated().sorted { a, b in
        if (a.element.taught == true) != (b.element.taught == true) { return a.element.taught == true }
        if a.element.portraitRank != b.element.portraitRank { return a.element.portraitRank < b.element.portraitRank }
        return scores[a.offset] == scores[b.offset] ? a.offset < b.offset : scores[a.offset] > scores[b.offset]
    }.map { $0.element }
}
func benchmark() {
    var profile = PricoveryProfile(id: UUID(), name: "Fixture", sources: [])
    profile.preferredTags = ["geology","photography","space","telescope","science","biology","birds","travel","dance","architecture"]
    var sample: [PricoveryClip] = []
    for i in 0..<180 {
        let route = i % 4 == 0 ? "shorts" : "post"
        var clip = PricoveryClip(url:"https://site\(i%5).example/\(route)/\(i)", title:"Coastal photography and migrating birds in winter \(i)", thumbnail:nil)
        clip.tags = ["topic\(i%25)", "coast", "day\(i%7)"]
        sample.append(clip)
    }
    var cache = PricoveryRanker()
    var before = [Double](), after = [Double]()
    for n in 0..<21 {
        profile.learnedTags["topic\(n)"] = (n%2 == 0 ? 1 : -1) * (n+1)
        let start = ProcessInfo.processInfo.systemUptime
        let old = baseline(sample, profile)
        let mid = ProcessInfo.processInfo.systemUptime
        let actual = cache.ordered(sample, profile: profile, vertical: true)
        let end = ProcessInfo.processInfo.systemUptime
        precondition(actual == old)
        before.append((mid-start)*1000)
        after.append((end-mid)*1000)
    }
    let a = before.dropFirst().sorted(), b = after.dropFirst().sorted()
    print("RANK_BENCH n=180 rounds=20 baseline_ms=\(a[10]) cached_ms=\(b[10]) baseline_p95=\(a[18]) cached_p95=\(b[18]) cold_old=\(before[0]) cold_new=\(after[0]) speedup=\(a[10]/b[10])")
    profile.preferredTags = ["topic16"]
    precondition(cache.ordered(sample, profile: profile, vertical: true) == baseline(sample,profile))
    var changed = sample
    changed[0].tags = ["topic3"]
    precondition(cache.ordered(changed, profile: profile, vertical: true) == baseline(changed,profile))
    let other = PricoveryProfile(id: UUID(), name:"Other", sources: [])
    precondition(cache.ordered(sample, profile: other, vertical: true) == baseline(sample,other))
}
benchmark()

private func checkSourceNoise() {
    let source = "https://www.Nasa.Com/video"
    let page = PricoveryClip(url:source,title:"www.Nasa.Com/video",thumbnail:nil,
        tags:["www","nasa","com","VIDEO","https://www.nasa.com/video?secret=private"])
    precondition(page.interestTags.isEmpty && page.displayTopics.isEmpty)
    var tagged = PricoveryClip(url:"https://cdn.example/12.mp4",
        title:"Astronomy • www.Nasa.Com/video?t=7 • 星雲望遠鏡",thumbnail:nil,
        accountSource:source,tags:["telescope","NASA","棕矮星","Video"])
    precondition(Set(tagged.interestTags) == Set(["astronomy","telescope","星雲望遠鏡","棕矮星"]))
    tagged.tags = ["https%3A%2F%2Fwww.nasa.com%2Fvideo%3Ftoken%3Ddemo"]
    precondition(tagged.displayTopics.isEmpty)
    let filename = PricoveryClip(url:"https://cdn.example/1.mp4",title:"1.mp4",thumbnail:nil)
    precondition(filename.interestTags.isEmpty)
    let elsewhere = PricoveryClip(url:"https://science.example/1",title:"NASA lunar observations",thumbnail:nil)
    precondition(elsewhere.interestTags.contains("nasa"))
    let user = PricoveryProfile(id:UUID(),name:"Space",sources:[PricoverySource(url:source)],preferredTags:["nasa"],
        learnedTags:["com":7,"nasa":4,"www":3,"video":3,"astronomy":5])
    precondition(PricoveryProfilePolicy.cleanLegacy(user) == ["astronomy":5] && user.preferredTags == ["nasa"])
    var ranker = PricoveryRanker()
    precondition(ranker.ordered([filename,page,elsewhere],profile:user,vertical:false).map(\.id) == [elsewhere.id,filename.id,page.id])
    print("PASS address stripping, genuine topics, explicit interests and old score cleanup")
}
checkSourceNoise()
