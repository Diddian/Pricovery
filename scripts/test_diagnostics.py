"""Exercise the actual diagnostics exporter with synthetic private data on the macOS runner."""
from pathlib import Path
import tempfile, subprocess

source = Path("Palladium/Views/Tabs/ConsoleTabView.swift").read_text()
code = source[source.index("enum Diagnostics {"):]
mock = """
import Foundation
#if os(Linux)
extension ProcessInfo { var isLowPowerModeEnabled: Bool { false } }
#endif
struct UIDevice { static let current = UIDevice(); let systemVersion = "fixture" }
enum Source: String { case app }
struct ConsoleLogEntry { let source: Source; let text: String }
"""
checks = """
Diagnostics.note("scan", 8)
let url = try Diagnostics.export([ConsoleLogEntry(source:.app, text:"error https://private.example/?token=NEVER_EXPORT Cookie: NEVER_EXPORT")])
let data = try Data(contentsOf: url)
let raw = String(decoding: data, as: UTF8.self)
precondition(!raw.contains("private.example") && !raw.contains("NEVER_EXPORT"))
let object = try JSONSerialization.jsonObject(with: data) as! [String:Any]
precondition((object["events"] as! [[String:Any]]).count == 1)
Diagnostics.clear()
precondition(!FileManager.default.fileExists(atPath:url.path))
print("Verified JSON diagnostics export, private data exclusion and clearing")
"""
with tempfile.TemporaryDirectory() as folder:
    file = Path(folder) / "export.swift"
    file.write_text(mock + code + checks)
    subprocess.run(["swift", str(file)], check=True)
