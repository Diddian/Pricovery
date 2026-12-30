"""Actual production field proof gate with synthetic scanner observations."""
from pathlib import Path
import tempfile, subprocess, sys
s=Path(sys.argv[1]).read_text()
a=s.index('    static func fieldControls(')
b=s.index('    static func negativeControls(',a)
gate=s[a:b]
tests=r'''
import Foundation
struct PricoveryClip {
    let stableKey:String
    var title="Synthetic title"
    var caption:String?="Synthetic description"
    var labelledTitle:Bool?=true
    var labelledCaption:Bool?=true
    var labelProofPaths:[String]?=["body>h1","body>p"]
}
enum FreshFetchCapture {
GATE
}
let old:[String:String]=[:],new=["body>h1":"title","body>p":"caption"]
let rows=(1...3).map{PricoveryClip(stableKey:"\($0)")}
func proof(_ old:[String:String],_ new:[String:String],_ rows:[PricoveryClip]) -> Bool {
  FreshFetchCapture.fieldControls(old:old,new:new,raw:rows,delivered:rows)
}
assert(proof(old,old,[]))
assert(proof(old,new,rows))
assert(!proof(old,new,Array(rows.prefix(2))))
assert(!proof(old,new,[rows[0],rows[0],rows[0]]))
assert(!proof(old,new,rows.map { var row=$0;row.labelProofPaths=["body>p"];return row }))
assert(!proof(old,new,rows.map { var row=$0;row.labelledTitle=false;return row }))
assert(!proof(old,["body>img":"thumbnail"],rows))
assert(!proof(["body>h1":"video"],["body>h1":"title"],rows))
assert(!proof(new,["body>h1":"title"],rows))
assert(!FreshFetchCapture.fieldControls(old:old,new:new,raw:[],delivered:rows))
print("10 actual field evidence promotion tests passed")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'fields.swift';p.write_text(tests.replace('GATE',gate));subprocess.run(['swift',str(p)],check=True)
