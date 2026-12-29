"""Actual Swift SourceActivity state: final stop survives job cleanup; resets each attempt."""
import pathlib,subprocess,sys,tempfile
s=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'Palladium/Views/ContentView.swift').read_text()
a=s.index('private struct FeedRefillWindow:');b=s.index('// Keep structural choices across sessions.',a)
code=s[a:b].replace('private struct','struct').replace('private enum','enum')
if 'recordRefillPhase' not in code:
 print('FAIL baseline has no independent last terminal reason');sys.exit(1)
fixture='''
var checks=0
func require(_ name:String,_ condition:Bool) { if !condition { print("FAIL \\(name)");fatalError(name) }; checks += 1;print("PASS \\(name)") }
var a=SourceActivity(number:1),b=SourceActivity(number:2)
a.recordRefillPhase(.running,attempt:true);a.recordRefillPhase(.stalled);a.recordRefillPhase(.running)
require("actual stall survives inflight cleanup",a.finalRefillPhase == .stalled)
require("other source remains isolated",b.finalRefillPhase == .noContinuation)
a.recordRefillPhase(.queued);require("late validation/queue does not erase reason",a.finalRefillPhase == .stalled)
a.recordRefillPhase(.running,attempt:true);require("next attempt cannot inherit old reason",a.finalRefillPhase == .noContinuation)
a.recordRefillPhase(.duplicate);a.recordRefillPhase(.running);require("repeated candidates have exact reason",a.finalRefillPhase == .duplicate)
a.recordRefillPhase(.running,attempt:true);a.recordRefillPhase(.gate);a.recordRefillPhase(.capacity);require("website gate not mislabeled exhaustion",a.finalRefillPhase == .gate)
a.recordRefillPhase(.running,attempt:true);a.recordRefillPhase(.exhausted);require("explicit extractor exhaustion remains distinct",a.finalRefillPhase == .exhausted)
a.recordRefillPhase(.running,attempt:true);a.recordRefillPhase(.cancelled);require("cancelled distinct",a.finalRefillPhase == .cancelled)
a.recordRefillPhase(.running,attempt:true);a.recordRefillPhase(.noSafeAdvance);require("no movement remains actionable",a.finalRefillPhase == .noSafeAdvance)
print("RESULT \\(checks)/9")
'''
assert 'state.recordRefillPhase(phase)' in s and 'state.recordRefillPhase(phase,attempt:attempt)' in s and '?.finalRefillPhase ?? .noContinuation' in s
with tempfile.TemporaryDirectory() as d:
 p=pathlib.Path(d)/'state.swift';p.write_text('import Foundation\n'+code+fixture);sys.exit(subprocess.run(['swift',str(p)]).returncode)
