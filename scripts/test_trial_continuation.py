#!/usr/bin/env python3
import os,subprocess,tempfile,sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
# B28 itemOnly returns without scheduling continuation, reflected by missing policy.
if 'private enum TrialContinuationPolicy' not in s:
 p='''enum TrialContinuationPolicy {enum Decision:Equatable{case reject,disabled,keepRunning,resumeExisting,restartOwner}; static func decide(profileMatches:Bool,ownerEnabled:Bool,exactDecodedFocus:Bool,automatic:Bool,hasRefill:Bool,hasCursor:Bool)->Decision{.reject}}\n'''
else:
 p=s[s.index('private enum TrialContinuationPolicy:') if 'private enum TrialContinuationPolicy:' in s else s.index('private enum TrialContinuationPolicy {'):s.index('private enum FeedRefillPhase:')].replace('private enum','enum',1)
checks='''
var failures=0
func check(_ label:String,_ ok:Bool){ print((ok ? "PASS " : "FAIL ")+label); if !ok{failures+=1} }
func decide(_ profile:Bool=true,_ owner:Bool=true,_ decoded:Bool=true,_ automatic:Bool=true,_ refill:Bool=false,_ cursor:Bool=false)->TrialContinuationPolicy.Decision{ TrialContinuationPolicy.decide(profileMatches:profile,ownerEnabled:owner,exactDecodedFocus:decoded,automatic:automatic,hasRefill:refill,hasCursor:cursor) }
check("new playable trial starts normal owner refill",decide() == .restartOwner)
check("existing cursor retained",decide(true,true,true,true,false,true) == .resumeExisting)
check("existing in-flight scan never cancelled",decide(true,true,true,true,true,true) == .keepRunning)
check("continuous off respected",decide(true,true,true,false,false,false) == .disabled)
check("wrong profile rejected",decide(false) == .reject)
check("unregistered/disabled owner rejected",decide(true,false) == .reject)
check("unverified resource cannot start continuation",decide(true,true,false) == .reject)
exit(failures == 0 ? 0 : 1)
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'main.swift';f.write_text('import Foundation\n'+p+checks)
 subprocess.run([os.environ.get('SWIFTC','swiftc'),str(f),'-o',d+'/test'],check=True)
 sys.exit(subprocess.run([d+'/test']).returncode)
