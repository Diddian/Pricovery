"""Portable regressions extracted from the production proof and poster code."""
from pathlib import Path
import tempfile
import subprocess

source = Path("Palladium/Views/ContentView.swift").read_text()
a = source.index("private struct PricoveryContinuationEvidence")
b = source.index("    @MainActor mutating func observe(", a)
c = source.index("    private static func usableLuma")
d = source.index("    private static func usableStill", c)
code = "import Foundation\n" + source[a:b] + "}\n"
code += source[c:d].replace("    private static func", "func", 1)
checks = r'''
private var proof = PricoveryContinuationEvidence()
precondition(!proof.record(["preload"],asset:"before",round:0))
for i in 1...5 { precondition(proof.record(["post-\(i)"],asset:"asset-\(i)",round:1)) }
precondition(!proof.ready)
precondition(!proof.record(["post-6"],asset:"asset-1",round:2))
precondition(!proof.record(["post-1","alias"],asset:"other",round:2))
precondition(proof.record(["post-6"],asset:"asset-6",round:2))
precondition(!proof.ready)
precondition(proof.record(["post-7"],asset:"asset-7",round:3))
precondition(proof.ready)
proof.exclude(["post-7"])
precondition(!proof.ready)
print("PASS distinct posts and decoded assets over three actual advances, with late example invalidation")

private var frame = PricoveryFrameEvidence()
precondition(!frame.record(.nan))
precondition(!frame.record(0))
precondition(!frame.record(0))
precondition(!frame.record(0.06))
precondition(frame.record(0.14))
precondition(!usableLuma(Array(repeating:0,count:256)))
precondition(!usableLuma(Array(repeating:80,count:256)))
precondition(usableLuma([18,30,58,120]))
print("PASS frames require real advancing timestamps and artwork rejects uniform placeholders")
'''
with tempfile.TemporaryDirectory() as work:
    test = Path(work) / "evidence.swift"
    test.write_text(code + checks)
    subprocess.run(["swift", str(test)], check=True)
