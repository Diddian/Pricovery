import importlib.util
import plistlib
import re
import tempfile
import unittest
import zipfile
from io import BytesIO
from pathlib import Path

from scripts.python_tests import helpers
from scripts.test_bundled_discovery import APP, ROOT, SCRIPTS, stage_scripts, staged_paths


class StagedPythonScriptsTests(unittest.TestCase):
    def test_feed_recognition_is_available_through_the_runtime_shim(self):
        from palladium_ytdlp import ytdlp

        spec = importlib.util.spec_from_file_location(
            "palladium_runtime_ytdlp", helpers.PYTHON_SERVICE_PATH / "yt_dlp_flow.py"
        )
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self.assertIs(module.pricovery_recognize, ytdlp.pricovery_recognize)

    def test_archive_gate_stages_the_actual_module_and_rejects_stale_code(self):
        for stale in (False, True):
            with self.subTest(stale=stale):
                ipa = BytesIO()
                with zipfile.ZipFile(ipa, "w") as archive:
                    for relative in staged_paths():
                        file = SCRIPTS / relative
                        data = file.read_bytes()
                        if stale and file.name == "threads.py":
                            data = b"# stale packaged extractor"
                        archive.writestr(APP + file.name, data)
                    manifest = ROOT / "Palladium/Resources/ManagedPipPackages.txt"
                    archive.writestr(APP + manifest.name, manifest.read_bytes())
                    privacy = ROOT / "Palladium/PrivacyInfo.xcprivacy"
                    archive.writestr(APP + privacy.name, privacy.read_bytes())
                with tempfile.TemporaryDirectory() as output, zipfile.ZipFile(ipa) as archive:
                    target = Path(output)
                    if stale:
                        with self.assertRaisesRegex(ValueError, "palladium_ytdlp/threads.py"):
                            stage_scripts(archive, target, verify_source=True)
                    else:
                        stage_scripts(archive, target, verify_source=True)
                        self.assertEqual((target / "palladium_ytdlp/threads.py").read_bytes(),
                                         (SCRIPTS / "palladium_ytdlp/threads.py").read_bytes())

    def test_native_privacy_manifest_declares_the_used_apis(self):
        manifest = plistlib.loads((ROOT / "Palladium/PrivacyInfo.xcprivacy").read_bytes())
        declarations = {entry["NSPrivacyAccessedAPIType"]: set(entry["NSPrivacyAccessedAPITypeReasons"])
                        for entry in manifest["NSPrivacyAccessedAPITypes"]}
        self.assertEqual(declarations["NSPrivacyAccessedAPICategoryUserDefaults"], {"CA92.1"})
        self.assertEqual(declarations["NSPrivacyAccessedAPICategorySystemBootTime"], {"35F9.1"})
        self.assertEqual(declarations["NSPrivacyAccessedAPICategoryFileTimestamp"], {"C617.1", "3B52.1"})
        self.assertFalse(manifest["NSPrivacyTracking"])

    def test_every_package_module_is_staged(self):
        swift_source = (helpers.PYTHON_SERVICE_PATH / "PythonScripts.swift").read_text(encoding="utf-8")
        staged = set(re.findall(r'"(palladium_ytdlp/[^"]+\.py)"', swift_source))
        package_dir = helpers.PYTHON_SERVICE_PATH / "palladium_ytdlp"
        modules = {f"palladium_ytdlp/{path.name}" for path in package_dir.glob("*.py")}

        self.assertEqual(modules - staged, set(), "add new modules to PythonScripts.stagedPythonFiles")
        self.assertEqual(staged - modules, set())


if __name__ == "__main__":
    unittest.main()
