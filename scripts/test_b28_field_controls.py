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
    var url = "https://fixture.test/media.mp4"
    var title="Synthetic title"
    var caption:String?="Synthetic description"
    var labelledTitle:Bool?=true
    var labelledCaption:Bool?=true
    var labelProofPaths:[String]?=["body>h1","body>p"]
    var labelProofValues:[String:[String:String]]?=[
        "title":["body>h1":"Synthetic title"],
        "caption":["body>p":"Synthetic description"]
    ]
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
assert(!proof(old,new,rows.map { var row=$0;row.labelProofPaths=["body>p"];row.labelProofValues?["title"]=nil;return row }))
assert(!proof(old,new,rows.map { var row=$0;row.labelledTitle=false;return row }))
assert(!proof(old,["body>img":"thumbnail"],rows))
assert(!proof(["body>h1":"video"],["body>h1":"title"],rows))
assert(!proof(new,["body>h1":"title"],rows))
assert(!FreshFetchCapture.fieldControls(old:old,new:new,raw:[],delivered:rows))
let withOld=["body>h1":"title"]
let withNew=["body>h1":"title","body>h2":"title"]
var one=rows
one[0].labelProofValues?["title"]?["body>h2"]="Synthetic title"
assert(!proof(withOld,withNew,one))
let all=rows.map { item -> PricoveryClip in
    var row=item
    row.labelProofValues?["title"]?["body>h2"]="Synthetic title"
    return row
}
assert(proof(withOld,withNew,all))
assert(!FreshFetchCapture.fieldControls(old:withOld,new:withNew,raw:[.init(stableKey:"other")],delivered:all))
assert(!FreshFetchCapture.fieldControls(old:withOld,new:withNew,raw:all.map { var row=$0;row.url += "?changed";return row },delivered:all))
assert(!proof(withOld,withNew,rows.map { var row=$0;row.labelProofValues?["caption"]?["body>h2"]="Synthetic title";return row }))
print("15 actual field evidence promotion tests passed")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'fields.swift';p.write_text(tests.replace('GATE',gate));subprocess.run(['swift',str(p)],check=True)
