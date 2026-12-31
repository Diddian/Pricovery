"""Actual Swift source-local tenth-last policy, same fixture red on B17."""
import pathlib,subprocess,sys,tempfile
s=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
if 'private func playableCandidate(' not in s or 'sourcePositions[owner]' not in s:
 print('FAIL baseline uses global selected index and threshold three');sys.exit(1)
helper='struct FeedRefillWindow:'+s.split('private struct FeedRefillWindow:',1)[1].split('private enum FeedRefillPhase:',1)[0]
fn='func playableCandidate('+s.split('private func playableCandidate(',1)[1].split('private func refillListings()',1)[0].replace('private func','func')
model='''import Foundation
struct PricoveryClip { let id:String; let accountSource:String?; var isImage=false; var linkedVideo:Bool?=nil; var postLink:String?=nil; var mediaEvidence:Bool?=nil }
struct Model {
var clips:[PricoveryClip]=[],pending:[PricoveryClip]=[]
var pages:[PricoveryClip]{clips+pending}
var selected:String?
var players:[String:Int]=[:],images:[String:Int]=[:]
var rejected:Set<String>=[],observed:Set<String>=[],validatedIDs:Set<String>=[]
var sourcePositions:[String:String]=[:]
var failedID:String?
'''+fn+'''
func window(_ owner:String)->FeedRefillWindow{refillWindows()[owner,default:FeedRefillWindow()]}
func decision(_ owner:String)->Bool {let w=window(owner);return w.needsRefill && !w.validationBacklog}
}
'''
fixture='''
func c(_ n:Int,_ source:String="A",isImage:Bool=false,linked:Bool=false)->PricoveryClip {.init(id:source+String(n),accountSource:source,isImage:isImage,linkedVideo:linked,postLink:linked ? "post":nil,mediaEvidence:!linked)}
var m=Model();m.clips=(1...11).flatMap{[c($0),c($0,"B")]};m.selected="A1";m.sourcePositions=["A":"A1"];m.validatedIDs=Set(m.clips.map(\\.id));m.players=Dictionary(uniqueKeysWithValues:m.clips.map{($0.id,1)})
var failures=0,checks=0
func check(_ name:String,_ passed:Bool){checks+=1;print((passed ? "PASS ":"FAIL ")+name);if !passed{failures+=1}}
check("eleven ready, current first, ten upcoming: no trigger",!m.decision("A"))
m.selected="A2";m.sourcePositions["A"]="A2";check("tenth-last source item triggers with nine ahead",m.decision("A"))
check("other unvisited source has eleven playable",m.window("B").playable==11 && !m.decision("B"))
m.selected="B2";m.sourcePositions["B"]="B2";check("mixed source uses separate last position, not global index",m.window("A").playable==9 && m.window("B").playable==9)
m.players.removeAll();check("validated cold clips remain playable inventory, not actual warm buffer",m.window("A").playable==9 && m.globalReadyAhead()==0)
m.pending=(12...16).map{c($0)};check("pending candidates not playable",m.window("A").playable==9 && m.window("A").awaitingValidation==5)
m.rejected.insert("A3");m.observed.insert("A4");check("rejected and previously seen omitted",m.window("A").playable==7)
m.pending += [c(99,isImage:true,linked:true)];m.images["A99"]=1;check("linked thumbnail not playable",m.window("A").playable==7)
m.pending += [c(100,isImage:true)];m.images["A100"]=1;check("genuine photo playable",m.window("A").playable==8)
m.pending=(101...112).map{c($0)};check("bounded validation backlog",!m.decision("A"))
private var rounds = FeedRefillRounds()
let a = URL(string:"https://first.fixture.test/feed")!
let b = URL(string:"https://other.fixture.test/feed")!
let owners = [a,b]
let above = FeedRefillWindow(playable:10)
let low = FeedRefillWindow(playable:9,awaitingValidation:5)
check("ten ahead does not trigger a mixed refresh",!rounds.offer(a,anchor:"1",window:above,owners:owners))
check("one initial scan targets twelve, held apart from five-per-refill",FeedRefillWindow.initialGoal == 12 && FeedRefillWindow.refillBatch == 5)
check("three playable plus three pending still need cursor continuation",FeedRefillWindow(playable:3,awaitingValidation:3).needsCursorContinuation)
check("nine ready plus two pending still need continuation",FeedRefillWindow(playable:9,awaitingValidation:2).needsCursorContinuation)
check("twelve inventory items can park cursor",!FeedRefillWindow(playable:9,awaitingValidation:3).needsCursorContinuation)
check("twelve ready can park cursor",!FeedRefillWindow(playable:12).needsCursorContinuation)
check("five in-flight candidates coalesce",low.validationBacklog)
check("four in-flight candidates leave room",!FeedRefillWindow(playable:9,awaitingValidation:4).validationBacklog)
for index in 2...4 {
 let anchor=String(index)
 check("each low-water position schedules both owners",rounds.offer(a,anchor:anchor,window:low,owners:owners))
 rounds.consume(a)
 check("a busy other owner retains its pending visit",rounds.pending == [b])
 check("a callback at the same position does not restart the round",!rounds.offer(a,anchor:anchor,window:low,owners:owners))
 rounds.consume(b)
}
check("swiping back does not repeat completed rounds",!rounds.offer(a,anchor:"2",window:low,owners:owners))
rounds.clear()
check("manual reset starts a new round generation",rounds.offer(a,anchor:"2",window:low,owners:owners))
rounds.consume(b)
check("a tail queues only the owner without earlier work",rounds.offerTail("last",owners:owners) && rounds.tailPending == [b] && rounds.pending == [a,b])
rounds.consume(b)
check("starting the catch-up clears its queue flag",rounds.tailPending.isEmpty && rounds.pending == [a])
check("the other surface cannot repeat the same tail",!rounds.offerTail("last",owners:owners))
check("a new tail waits when its only source is already queued",!rounds.offerTail("new",owners:[a]))
rounds.consume(a)
check("a previously blocked tail can queue once the source is idle",rounds.offerTail("new",owners:[a]) && rounds.tailPending == [a])
rounds.clear()
check("reset forgets fallback tail and pending mode",rounds.tailPending.isEmpty && rounds.offerTail("new",owners:[a]))

let sources = (0..<10).map { URL(string:"https://site\\($0).fixture.test/feed")! }
for interrupted in sources {
    rounds.clear()
    check("all sources queue at this tail",rounds.offerTail("pause",owners:sources))
    let work = rounds.consume(interrupted)!
    check("starting a job consumes exactly one source",rounds.pending.count == sources.count - 1)
    rounds.resume(work)
    rounds.resume(work)
    check("pausing requeues once and retains append-only mode",rounds.pending.count == sources.count && rounds.tailPending.count == sources.count)
    for source in sources { check("each resumed source remains append-only",rounds.consume(source)?.appendOnly == true) }
    check("completed tail cannot start again",!rounds.offerTail("pause",owners:sources))
    rounds.clear()
    rounds.resume(work)
    check("work from before a profile/feed reset cannot return",rounds.pending.isEmpty)
}
rounds.clear()
for round in 1...3 {
    let tail = "ten-source-tail-\\(round)"
    check("new tail offers round to all ten sources",rounds.offerTail(tail,owners:sources))
    for source in sources {
        check("one append-only visit per source per round",rounds.consume(source)?.appendOnly == true && rounds.consume(source) == nil)
    }
    check("finished tail cannot repeat",rounds.pending.isEmpty && !rounds.offerTail(tail,owners:sources))
}
rounds.clear()
check("regular refill queues",rounds.offer(a,anchor:"normal",owners:[a]))
private let normal = rounds.consume(a)!
rounds.resume(normal)
check("regular refill keeps its original mode",rounds.consume(a)?.appendOnly == false)
print("RESULT \\(checks-failures)/\\(checks)");exit(failures==0 ? 0:1)
'''
with tempfile.TemporaryDirectory() as d:
 p=pathlib.Path(d)/'fixture.swift';p.write_text('import Foundation\n'+helper+model.replace('import Foundation\n','')+fixture);sys.exit(subprocess.run(['swift',str(p)]).returncode)
