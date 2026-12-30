"""Exercise the actual IPA version extraction on original and generated projects."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = (ROOT / 'build_ipa.sh').read_text()
BLOCK = SCRIPT[SCRIPT.index('APP_BUILD='):SCRIPT.index('echo "📦 IPA will be named:')]

class IPANameTests(unittest.TestCase):
    def run_case(self, xc=None, pbx=None, adapter=False):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            project = root / 'Palladium.xcodeproj'
            project.mkdir()
            if adapter:
                shutil.copy(ROOT / 'Palladium.xcodeproj/project.xcproj', project)
                (root / 'Xcode26').mkdir()
                shutil.copy(ROOT / 'Xcode26/project.pbxproj', root / 'Xcode26')
                subprocess.run(['python3', str(ROOT/'Xcode26/prepare.py'), '--project'], cwd=root, check=True)
            else:
                if xc is not None: (project/'project.xcproj').write_text(xc)
                if pbx is not None: (project/'project.pbxproj').write_text(pbx)
            return subprocess.run(['zsh','-ec','PROJECT_NAME=Palladium; BUILD_REF=test\n'+BLOCK+'\nprint -r -- "$IPA_NAME"'],cwd=root,text=True,capture_output=True)
    def assert_name(self, result, number=21):
        self.assertEqual(result.returncode, 0, result.stderr+result.stdout)
        self.assertEqual(result.stdout.strip(), f'Pricovery-Build-{number}-test.ipa')
    def test_original(self): self.assert_name(self.run_case(xc='    "APP_BUILD": "21",\n'))
    def test_actual_adapter(self): self.assert_name(self.run_case(adapter=True), number=27)
    def test_native_duplicate_configs(self): self.assert_name(self.run_case(pbx='\tAPP_BUILD = 21;\n\tAPP_BUILD = 21;\n'))
    def test_conflicting_configs(self): self.assertNotEqual(self.run_case(pbx='APP_BUILD = 21;\nAPP_BUILD = 18;\n').returncode, 0)
    def test_conflicting_formats(self): self.assertNotEqual(self.run_case(xc='"APP_BUILD": "21",\n',pbx='APP_BUILD = 18;\n').returncode, 0)
    def test_missing(self): self.assertNotEqual(self.run_case().returncode, 0)
    def test_invalid(self): self.assertNotEqual(self.run_case(pbx='APP_BUILD = nope;\n').returncode, 0)
