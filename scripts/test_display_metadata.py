"""Compile the production Foundation display helper, no network."""
from pathlib import Path
import tempfile,subprocess
s=Path('Palladium/Views/ContentView.swift').read_text()
a=s.index('private enum PricoveryDisplayMetadata');b=s.index('private struct PricoveryClip:',a)
helper=s[a:b]
tests=r'''
let addresses:[String?]=["https://www.media.nasa.gov/watch?v=one","https://cdn.nasa.gov/v.mp4"]
precondition(PricoveryDisplayMetadata.label("NASA",addresses:addresses)=="NASA")
precondition(PricoveryDisplayMetadata.label(nil,addresses:["https://m.news.example.co.uk/feed"])=="Example")
precondition(PricoveryDisplayMetadata.caption("NASA - Actual caption",site:"NASA",addresses:addresses)=="Actual caption")
precondition(PricoveryDisplayMetadata.caption("nasa.gov: Actual caption",site:"NASA",addresses:addresses)=="Actual caption")
precondition(PricoveryDisplayMetadata.caption("Exploring NASA - today",site:"NASA",addresses:addresses)=="Exploring NASA - today")
precondition(PricoveryDisplayMetadata.caption("NASA-related research",site:"NASA",addresses:addresses)=="NASA-related research")
precondition(PricoveryDisplayMetadata.caption("NASAX - Unrelated",site:"NASA",addresses:addresses)=="NASAX - Unrelated")
print("7/7 actual Foundation display metadata checks")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'display.swift';p.write_text('import Foundation\n'+helper+'\n'+tests)
 subprocess.run(['swift',str(p)],check=True)
