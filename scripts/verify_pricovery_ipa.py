"""Check the deliverable after archiving, including generated Info.plist keys."""
import pathlib
import plistlib
import re
import sys
import zipfile

ipa = pathlib.Path(sys.argv[1])
root = "Payload/Pricovery.app/"
with zipfile.ZipFile(ipa) as archive:
    app = plistlib.loads(archive.read(root + "Info.plist"))
    extension = plistlib.loads(archive.read(root + "PlugIns/ShareExtension.appex/Info.plist"))
    for key, expected in {
        "CFBundleName": "Pricovery",
        "CFBundleDisplayName": "Pricovery",
        "CFBundleExecutable": "Pricovery",
        "CFBundleIdentifier": "com.diddian.pricovery",
    }.items():
        assert app.get(key) == expected, (key, app.get(key))
    assert {"UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight", "UIInterfaceOrientationPortrait"} <= set(app["UISupportedInterfaceOrientations"])
    assert ipa.name.startswith("Pricovery-")
    if build := re.match(r"Pricovery-Build-(\d+)-", ipa.name):
        for bundle in (app, extension):
            assert bundle.get("CFBundleVersion") == build[1], (bundle.get("CFBundleIdentifier"), bundle.get("CFBundleVersion"))
    assert archive.getinfo(root + "Pricovery").file_size > 0
    assert archive.getinfo(root + "Assets.car").file_size > 0
    assert app["CFBundleIcons"]["CFBundlePrimaryIcon"]["CFBundleIconName"] == "Pricovery", app.get("CFBundleIcons")
    assert extension["CFBundleIdentifier"] == "com.diddian.pricovery.ShareExtension"
    assert extension["CFBundleDisplayName"] == "Pricovery"
    assert "pricovery" in app["CFBundleURLTypes"][0]["CFBundleURLSchemes"]
    assert any(n.startswith(root+"python-packages/yt_dlp/") for n in archive.namelist())
    print("Verified Pricovery executable, names, bundle IDs, primary icon, share extension and yt-dlp.")
