"""Real preference helper and source-owner guards, separate from native UI toggle test."""
from pathlib import Path
import tempfile,subprocess
s=Path('Palladium/Views/ContentView.swift').read_text()
settings=Path('Palladium/Views/Tabs/Settings/AdvancedSettingsView.swift').read_text()
assert 'Toggle("Debug Toast", isOn: $debugToastEnabled)' in settings
assert 'PricoveryDebugToastPreference.enabled()' in s and 'if debugToastEnabled, let diagnostic = model.scanToast' in s
assert 'if !enabled { model.clearScanToast() }' in s and 'state.counts' in s and 'Diagnostics.note' in s
a=settings.index('enum PricoveryDebugToastPreference');b=settings.index('struct AdvancedSettingsView',a)
tests=r'''
let suite = "pricovery.debug.toast.test."+UUID().uuidString
let defaults = UserDefaults(suiteName:suite)!
defer { defaults.removePersistentDomain(forName:suite) }
precondition(!PricoveryDebugToastPreference.enabled(in:defaults))
defaults.set(true,forKey:PricoveryDebugToastPreference.defaultsKey)
precondition(PricoveryDebugToastPreference.enabled(in:defaults))
precondition(PricoveryDebugToastPreference.enabled(in:UserDefaults(suiteName:suite)!))
defaults.set(false,forKey:PricoveryDebugToastPreference.defaultsKey)
precondition(!PricoveryDebugToastPreference.enabled(in:defaults))
print("4/4 isolated preference checks")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'debug.swift';p.write_text('import Foundation\n'+settings[a:b]+'\n'+tests)
 subprocess.run(['swift',str(p)],check=True)
