"""Independent exact-source gates and executable Swift demonstration identity fixture."""
import pathlib, subprocess, sys, tempfile
source=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
approve=source.split('private func approve(_ report: FeedSurvey',1)[1].split('private func cancelSearch()',1)[0]
start=source.split('func startBrowserFeed(_ request:',1)[1].split('func acceptFeedResults(',1)[0]
refresh=source.split('func refresh(busy: Bool',1)[1].split('private static let feedIDKeys',1)[0]
checks={
 'Teach hands off active source': 'demonstrationKeys:demonstration' in approve and 'demonstration:request.demonstrationKeys' in start and 'updated[i].sources[j].enabled = true' in source,
 'no demonstration import': 'request.reviewed.testedRules != nil ?' in start and 'request.publishedFocusID.map' in start and 'request.demonstrationKeys == nil && installReviewed' in start and 'batch.testedRules == nil { keys.formUnion(PricoveryTeachingIdentity.keys(batch.focus)) }' in approve,
 'persist source-local hash union': 'var demonstrationKeys: Set<String>? = nil' in source and '(old.demonstrationKeys ?? []).union(demonstration)' in source,
 'scanner and central admission exclusion': ('scanner.demonstrationKeys = activeProfile.sources' in source or ('let learned = activeProfile.sources.first(where:{ $0.url == url.absoluteString })' in source and 'scanner.demonstrationKeys = learned?.demonstrationKeys' in source)) and 'demonstrated($0)' in source and 'PricoveryTeachingIdentity.excludes(candidate,keys)' in source,
 'same learned semantic movement and manual scroll': 'mode == .manual || total > previous' in source and 'await Self.advanceAction(web,plan:step)' in source,
 'per-source queue low water': 'static let threshold = 9' in source and 'window(url).needsRefill && !window(url).validationBacklog' in source and 'sourcePositions[owner]' in source and '!rejected.contains(clip.id) && !observed.contains(clip.id)' in source,
 'manual refresh replaces; automatic appends': 'manual: Bool' in refresh and 'resetFeed()' in refresh and 'autoRefresh.offer(current' in source and 'runTaughtArrival(url,profile:profile,token:token,stamp:stamp)' in source and 'generation = UUID()' in source and 'endCursors()' in source,
 'gates and bounded repeat cancellation': 'if admitted == 0 && !reopen' in source and '(self.refillMisses[url] ?? 0) >= 3' in source and 'onGate(); close(); return batch' in source and 'profileID == profile' in start,
 'diagnostic actual observations not fabricated': 'state.counts[.observedMedia' in source and 'state.counts[.queued' in source and 'state.counts[.demonstrationSkipped' in source and 'state.status' in source,
}
for name,passed in checks.items():print(('PASS ' if passed else 'FAIL ')+name)
if not all(checks.values()):sys.exit(1)
helper='enum PricoveryTeachingIdentity {'+source.split('private enum PricoveryTeachingIdentity {',1)[1].split('\nprivate enum FeedEvent:',1)[0]
trial=source.split('private final class PricoverySourceTrial:',1)[1]
candidate='struct PricoverySourceTrial { struct Candidate: Decodable {'+trial.split('struct Candidate: Decodable {',1)[1].split('\n    struct Snapshot:',1)[0]+'\n}'
model=source.split('struct PricoverySource: Codable, Identifiable, Hashable {',1)[1].split('\nstruct PricoveryProfile:',1)[0]
fixture='''import Foundation
import CryptoKit
struct PricoveryBookmarks { static func fingerprint(_ text:String)->String { Data(SHA256.hash(data:Data(text.utf8))).base64EncodedString() } }
struct PricoveryClip { let url:String; let stableKey:String; let postLink:String?; let isImage:Bool; let kind:String? }
struct PricoverySource: Codable, Identifiable, Hashable {'''+model+'\n'+candidate+'\n'+helper+'''
func clip(_ i:Int, signed:String="x") -> PricoveryClip {
 let post="https://fixture.test/shorts/\\(i)"
 return PricoveryClip(url:"https://cdn.fixture.test/\\(i).mp4?token=\\(signed)",stableKey:post,postLink:post,isImage:false,kind:"directVideo")
}
let initial=(1...6).map {clip($0)}
let keys=initial.reduce(into:Set<String>()) { $0.formUnion(PricoveryTeachingIdentity.keys($1)) }
var src=PricoverySource(url:"https://fixture.test/feed");src.demonstrationKeys=keys;src.enabled=true
let bytes=try JSONEncoder().encode(src);let restored=try JSONDecoder().decode(PricoverySource.self,from:bytes)
assert(restored.isEnabled && restored.taughtFeed && restored.demonstrationKeys==keys)
assert(!String(decoding:bytes,as:UTF8.self).contains("cdn.fixture.test"))
let candidate=(1...60).map {clip($0,signed:"new")}
let unseen=candidate.filter{ !PricoveryTeachingIdentity.excludes($0,restored.demonstrationKeys!) }
assert(unseen.count==54 && unseen.first?.stableKey.hasSuffix("/7")==true)
let same=PricoveryClip(url:"https://cdn.fixture.test/7.mp4?token=x",stableKey:"https://fixture.test/shorts/7",postLink:"https://fixture.test/shorts/7",isImage:false,kind:"directVideo")
assert(!PricoveryTeachingIdentity.excludes(same,keys))
assert(PricoveryTeachingIdentity.excludes(clip(1,signed:"rotated"),keys))
assert(PricoverySource(url:"https://other.test/feed").demonstrationKeys==nil)
assert(PricoveryTeachingIdentity.lowWater==9)
print("PASS real Swift source persistence, 60-post fixture, 54 unseen, rotated alias, profile/source-local state, tenth-last / nine ahead")
'''
with tempfile.TemporaryDirectory() as temp:
 file=pathlib.Path(temp)/'fixture.swift';file.write_text(fixture);subprocess.run(['swift',str(file)],check=True)
