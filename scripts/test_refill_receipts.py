#!/usr/bin/env python3
import os,subprocess,tempfile,sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
p=s[s.index('private struct FeedRefillWindow:'):s.index('private enum FeedRefillPhase:')].replace('private struct','struct')
# Baseline adapters are limited to absent APIs; tests still execute real B26 tail logic.
if 'struct FeedRejectedResources' not in p:
 p+='struct FeedRejectedResources { mutating func record(owner:String,key:String){}; func contains(owner:String,key:String)->Bool {false}; mutating func clear(owner:String){}; mutating func clear(){} }\n'
 p=p.replace('var playable = 0','var playable = 0\n var resident=0').replace('excluded: Bool)','excluded: Bool, resident: Bool = false)')
checks='''
var failures=0
func verify(_ title:String,_ ok:Bool){ print((ok ? "PASS " : "FAIL ")+title); if !ok { failures+=1 } }
let a=URL(string:"https://a.example")!,b=URL(string:"https://b.example")!,c=URL(string:"https://c.example")!
var r=FeedRefillRounds()
verify("first idle source",r.offerTail("tail",owners:[a])); let request=r.consume(a)!
verify("late free source gets same tail",r.offerTail("tail",owners:[b]) && r.pending.contains(b))
verify("same owner cannot spin",!r.offerTail("tail",owners:[a]))
verify("third owner eligible",r.offerTail("tail",owners:[c]))
r.resume(request); verify("cancelled request retains exact owner and append-only",r.consume(a)?.appendOnly==true)
r.clear(); verify("new generation allows current tail",r.offerTail("tail",owners:[a]))
var bad=FeedRejectedResources(); for i in 0..<12 { bad.record(owner:"a",key:"bad\\(i)") }
let later=(0..<13).map{ $0<12 ? "bad\\($0)" : "new" }.filter{ !bad.contains(owner:"a",key:$0) }
verify("12 invalid resources no longer fill backlog",later == ["new"])
verify("another source not poisoned",!bad.contains(owner:"b",key:"bad0"))
bad.clear(owner:"a"); verify("explicit retry clears rejected resources",!bad.contains(owner:"a",key:"bad0"))
var w=FeedRefillWindow(); for i in 0..<12 { w.add(ready:true,excluded:false,resident:i<3) }; verify("12 validated distinct from 3 resident",w.playable==12 && w.resident==3)
exit(failures == 0 ? 0 : 1)
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'main.swift';f.write_text('import Foundation\n'+p+checks)
 subprocess.run([os.environ.get('SWIFTC','swiftc'),str(f),'-o',d+'/test'],check=True)
 sys.exit(subprocess.run([d+'/test']).returncode)
