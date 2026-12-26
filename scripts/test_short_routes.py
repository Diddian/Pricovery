"""Run the production Swift destination policy without a simulator."""
from pathlib import Path
import tempfile
import subprocess

source = Path("Palladium/Views/ContentView.swift").read_text()
start = source.index("private struct ShortDestination:")
end = source.index("private struct PricoveryClip:", start)
checks = """
for (host, path) in [("youtube.com", "/shorts"), ("www.instagram.com", "/reels"), ("facebook.com", "/reel"), ("www.tiktok.com", "/foryou"), ("snapchat.com", "/spotlight")] {
    let choice = ShortDestination.match(URL(string: "https://" + host + "/")!)
    precondition(URL(string: choice!.address)!.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")) == String(path.dropFirst()))
}
for url in ["https://youtube.com/watch?v=abc", "https://youtube.com.example.org/", "https://www.instagram.com/reel/123/", "https://youtube.com/?v=abc", "https://example.org"] {
    precondition(ShortDestination.match(URL(string: url)!) == nil)
}
print("Verified 5 short feeds and 5 direct link / host exclusions.")
"""
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "routes.swift"
    script.write_text("import Foundation\n" + source[start:end] + checks)
    subprocess.run(["swift", str(script)], check=True)
