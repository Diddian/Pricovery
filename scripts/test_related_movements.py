#!/usr/bin/env python3
import os,subprocess,tempfile,sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
enum=s[s.index('private enum FeedDirection:'):s.index('private struct ManualPairEvidence:')].replace('private enum','enum',1)
policy=s[s.index('private struct FeedContinuation:'):s.index('    var route = ""',s.index('private struct FeedContinuation:'))].replace('private struct','struct',1)+'}\n'
# Reconstruct the shipped B26 policy from its actual methods for red tests.
if 'func setRelatedMovements' not in policy:
 policy=policy.rstrip()[:-1]+'''var relatedMovements:[FeedDirection] { hasRelatedRight ? [.right] : [] }
 var primaryMovements:[FeedDirection] { movements.filter { !relatedMovements.contains($0) } }
 mutating func setRelatedMovements(_ values:[FeedDirection])->Bool { false }
 }'''
checks='''
func verify(_ label:String,_ ok:Bool){ print((ok ? "PASS " : "FAIL ")+label); if !ok { failed += 1 } }
var failed=0
var p=FeedContinuation(); p.setMovements([.left]); verify("single historical horizontal",p.primaryMovements == [.left] && p.relatedMovements.isEmpty)
p.setMovements([.down,.left]); verify("old ambiguous multidirection intact",p.primaryMovements == [.down,.left] && p.relatedMovements.isEmpty)
verify("explicit taught left branch",p.setRelatedMovements([.left]) && p.primaryMovements == [.down] && p.relatedMovements == [.left])
let encoded=try JSONEncoder().encode(p); let decoded=try JSONDecoder().decode(FeedContinuation.self,from:encoded); verify("stored direction round trip",decoded.relatedMovements == [.left])
p.setMovements([.left,.down]); verify("select taught down even with horizontal primary",p.setRelatedMovements([.down]) && p.primaryMovements == [.left] && p.relatedMovements == [.down])
verify("reject untaught and all-related directions",!p.setRelatedMovements([.right]) && !p.setRelatedMovements([.down,.left]) && p.relatedMovements == [.down])
verify("explicit disable",p.setRelatedMovements([]) && p.relatedMovements.isEmpty && p.primaryMovements == [.left,.down])
var legacy=FeedContinuation(); legacy.setMovements([.down,.right]); verify("legacy B26 right branch preserved",legacy.relatedMovements == [.right] && legacy.primaryMovements == [.down]); verify("explicit disable on legacy",legacy.setRelatedMovements([]) && legacy.primaryMovements == [.down,.right])
exit(failed == 0 ? 0 : 1)
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'main.swift'; f.write_text('import Foundation\n'+enum+policy+checks)
 subprocess.run([os.environ.get('SWIFTC','swiftc'),str(f),'-o',d+'/test'],check=True)
 sys.exit(subprocess.run([d+'/test']).returncode)
