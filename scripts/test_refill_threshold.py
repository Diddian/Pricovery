"""Actual Swift source-local fifth-last policy, same fixture red on B17."""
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
var m=Model();m.clips=(1...6).flatMap{[c($0),c($0,"B")]};m.selected="A1";m.sourcePositions=["A":"A1"];m.validatedIDs=Set(m.clips.map(\\.id));m.players=Dictionary(uniqueKeysWithValues:m.clips.map{($0.id,1)})
var failures=0,checks=0
func check(_ name:String,_ passed:Bool){checks+=1;print((passed ? "PASS ":"FAIL ")+name);if !passed{failures+=1}}
check("six ready, current first, five upcoming: no trigger",!m.decision("A"))
m.selected="A2";m.sourcePositions["A"]="A2";check("fifth-last source item triggers with four ahead",m.decision("A"))
check("other unvisited source has six playable",m.window("B").playable==6 && !m.decision("B"))
m.selected="B2";m.sourcePositions["B"]="B2";check("mixed source uses separate last position, not global index",m.window("A").playable==4 && m.window("B").playable==4)
m.players.removeAll();check("validated cold clips remain playable inventory, not actual warm buffer",m.window("A").playable==4 && m.globalReadyAhead()==0)
m.pending=(7...11).map{c($0)};check("pending candidates not playable",m.window("A").playable==4 && m.window("A").awaitingValidation==5)
m.rejected.insert("A3");m.observed.insert("A4");check("rejected and previously seen omitted",m.window("A").playable==2)
m.pending += [c(99,isImage:true,linked:true)];m.images["A99"]=1;check("linked thumbnail not playable",m.window("A").playable==2)
m.pending += [c(100,isImage:true)];m.images["A100"]=1;check("genuine photo playable",m.window("A").playable==3)
m.pending=(101...112).map{c($0)};check("bounded validation backlog",!m.decision("A"))
private var rounds = FeedRefillRounds()
let a = URL(string:"https://first.fixture.test/feed")!
let b = URL(string:"https://other.fixture.test/feed")!
let owners = [a,b]
let above = FeedRefillWindow(playable:5)
let low = FeedRefillWindow(playable:4,awaitingValidation:12)
check("five ahead does not trigger a mixed refresh",!rounds.offer(a,anchor:"1",window:above,owners:owners))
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
print("RESULT \\(checks-failures)/\\(checks)");exit(failures==0 ? 0:1)
'''
with tempfile.TemporaryDirectory() as d:
 p=pathlib.Path(d)/'fixture.swift';p.write_text('import Foundation\n'+helper+model.replace('import Foundation\n','')+fixture);sys.exit(subprocess.run(['swift',str(p)]).returncode)
