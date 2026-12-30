#!/usr/bin/env python3
import os,subprocess,tempfile,sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
if 'private struct FeedRefreshReceipt:' not in s:
    # B27 model returns after issuing refresh, no receipt exists. A baseline
    # adapter represents exactly this missing UI contract, not invented outcomes.
    p='''struct FeedRefreshReceipt { enum Phase:Equatable{case checking,waitingEngine,validating,firstPlayable,noFresh,blocked,cancelled}; let generation:UUID; var phase:Phase = .checking; var inProgress:Bool{false}; var canRetry:Bool{false}; var status:String{""}; mutating func update(generation:UUID,active:Bool,engineBusy:Bool,scanning:Bool,validating:Bool,terminal:String?,blocked:Bool){}; mutating func accept(generation:UUID,isHeld:Bool,isWarm:Bool)->Bool{false} }\n'''
else:
    p=s[s.index('private struct FeedRefreshReceipt:'):s.index('private enum FeedRefillPhase:')].replace('private struct','struct',1)
checks='''
var failures=0
func verify(_ title:String,_ ok:Bool){ print((ok ? "PASS " : "FAIL ")+title);if !ok{failures+=1} }
let g=UUID(), stale=UUID(); var r=FeedRefreshReceipt(generation:g)
verify("request acknowledges ongoing scan",r.phase == .checking && r.inProgress)
verify("held anchor is not fresh",!r.accept(generation:g,isHeld:true,isWarm:false) && r.phase == .checking)
verify("warm cache is not fresh",!r.accept(generation:g,isHeld:false,isWarm:true))
verify("stale completion cannot settle",!r.accept(generation:stale,isHeld:false,isWarm:false))
r.update(generation:g,active:true,engineBusy:true,scanning:true,validating:false,terminal:nil,blocked:false);verify("extractor wait visible",r.phase == .waitingEngine && r.inProgress)
r.update(generation:g,active:true,engineBusy:false,scanning:true,validating:true,terminal:nil,blocked:false);verify("queued candidate still validating",r.phase == .validating && r.inProgress)
verify("genuine verified fresh playable commits",r.accept(generation:g,isHeld:false,isWarm:false) && r.phase == .firstPlayable && !r.inProgress)
r.update(generation:g,active:false,engineBusy:false,scanning:false,validating:false,terminal:nil,blocked:false);verify("terminal absorbs cancellation",r.phase == .firstPlayable)
var e=FeedRefreshReceipt(generation:g);e.update(generation:stale,active:true,engineBusy:false,scanning:false,validating:false,terminal:"empty",blocked:false);verify("old terminal cannot settle new receipt",e.phase == .checking)
e.update(generation:g,active:true,engineBusy:false,scanning:false,validating:false,terminal:"No fresh posts",blocked:false);verify("no fresh shows retry, not success",e.phase == .noFresh && e.canRetry && e.status == "No fresh posts")
var b=FeedRefreshReceipt(generation:g); b.update(generation:g,active:true,engineBusy:false,scanning:false,validating:false,terminal:"Auth needed",blocked:true);verify("blocked reason preserved",b.phase == .blocked && b.canRetry && b.status == "Auth needed")
var c=FeedRefreshReceipt(generation:g);c.update(generation:g,active:false,engineBusy:true,scanning:true,validating:true,terminal:nil,blocked:false);verify("hidden cancellation explicit",c.phase == .cancelled && c.canRetry && !c.accept(generation:g,isHeld:false,isWarm:false))
exit(failures == 0 ? 0 : 1)
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'main.swift';f.write_text('import Foundation\n'+p+checks)
 subprocess.run([os.environ.get('SWIFTC','swiftc'),str(f),'-o',d+'/test'],check=True)
 sys.exit(subprocess.run([d+'/test']).returncode)
