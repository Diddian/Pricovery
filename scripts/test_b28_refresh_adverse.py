#!/usr/bin/env python3
"""Actual extracted FeedRefreshReceipt B28 portable state-machine tests; no UI runtime."""
from pathlib import Path
import tempfile,subprocess,sys
s=Path(sys.argv[1]).read_text()
a=s.index('private struct FeedRefreshReceipt: Equatable')
b=s.index('private enum FeedRefillPhase',a)
fixture='import Foundation\n'+s[a:b]+r'''
func check(_ name:String,_ block:()->Bool){let ok=block();print(ok ? "PASS" : "FAIL",name);precondition(ok,name)}
let g=UUID(), stale=UUID()
private func update(_ r:inout FeedRefreshReceipt,_ generation:UUID=g,active:Bool=true,busy:Bool=false,scanning:Bool=false,validation:Bool=false,terminal:String?=nil,blocked:Bool=false){
 r.update(generation:generation,active:active,engineBusy:busy,scanning:scanning,validating:validation,terminal:terminal,blocked:blocked)
}
check("new receipt checking, nonterminal, no retry"){
 let r=FeedRefreshReceipt(generation:g);return r.phase == .checking && r.inProgress && !r.canRetry
}
check("stale generation cannot move, terminate, or admit"){
 var r=FeedRefreshReceipt(generation:g);update(&r,stale,active:false)
 let old=r;return !r.accept(generation:stale,isHeld:false,isWarm:false) && r==old && r.phase == .checking
}
check("engine waiting preserves explicit state while discovery/validation pending"){
 var r=FeedRefreshReceipt(generation:g);update(&r,busy:true,scanning:true,validation:true,terminal:"x")
 return r.phase == .waitingEngine && r.inProgress && r.status.contains("existing")
}
check("genuine new admission while engine waiting allowed and terminal"){
 var r=FeedRefreshReceipt(generation:g);update(&r,busy:true)
 return r.accept(generation:g,isHeld:false,isWarm:false) && r.phase == .firstPlayable && !r.inProgress && !r.canRetry
}
check("engine ready transitions to checking when scanner resumes"){
 var r=FeedRefreshReceipt(generation:g);update(&r,busy:true);update(&r,scanning:true)
 return r.phase == .checking
}
check("engine released while no work scheduled must not remain misleadingly waiting [adverse]"){
 var r=FeedRefreshReceipt(generation:g);update(&r,busy:true);update(&r)
 return r.phase != .waitingEngine
}
check("held old item and warm cache are not fresh evidence"){
 var r=FeedRefreshReceipt(generation:g);update(&r,validation:true)
 return !r.accept(generation:g,isHeld:true,isWarm:false) && !r.accept(generation:g,isHeld:false,isWarm:true) && r.phase == .validating
}
check("scanning and validation never equal success"){
 var r=FeedRefreshReceipt(generation:g);update(&r,scanning:true);update(&r,scanning:true,validation:true)
 return r.phase == .validating && r.inProgress
}
check("late genuine frame accepted exactly once and absorbs other terminal updates"){
 var r=FeedRefreshReceipt(generation:g);update(&r,validation:true)
 guard r.accept(generation:g,isHeld:false,isWarm:false) else{return false}
 update(&r,active:false,terminal:"timeout",blocked:true)
 return r.phase == .firstPlayable && !r.accept(generation:g,isHeld:false,isWarm:false)
}
check("no new media is explicit and retryable; late admission rejected"){
 var r=FeedRefreshReceipt(generation:g);update(&r,terminal:"No fresh candidates")
 return r.phase == .noFresh && r.canRetry && !r.inProgress && r.status == "No fresh candidates" && !r.accept(generation:g,isHeld:false,isWarm:false)
}
check("access blocked terminal has exact explanation"){
 var r=FeedRefreshReceipt(generation:g);update(&r,terminal:"Sign in required",blocked:true)
 return r.phase == .blocked && r.canRetry && r.status == "Sign in required"
}
check("cancellation preempts busy and pending work; late results cannot revive"){
 var r=FeedRefreshReceipt(generation:g);update(&r,active:false,busy:true,scanning:true,validation:true)
 update(&r,scanning:true)
 return r.phase == .cancelled && r.canRetry && !r.accept(generation:g,isHeld:false,isWarm:false)
}
check("blocked/no-fresh cannot overwrite fresh generation"){
 var r=FeedRefreshReceipt(generation:g);update(&r,stale,terminal:"stale",blocked:true)
 return r.phase == .checking
}
check("new retry gets fresh generation; old results rejected"){
 var r=FeedRefreshReceipt(generation:stale);update(&r,stale,terminal:"none")
 r=FeedRefreshReceipt(generation:g)
 return !r.accept(generation:stale,isHeld:false,isWarm:false) && r.accept(generation:g,isHeld:false,isWarm:false)
}
'''
with tempfile.TemporaryDirectory(dir=str(Path(__file__).parent)) as d:
 p=Path(d)/'probe.swift';p.write_text(fixture)
 subprocess.run(['swiftc','-module-cache-path',str(Path(d)/'cache'),str(p),'-o',str(Path(d)/'probe')],check=True)
 subprocess.run([str(Path(d)/'probe')],check=True)
