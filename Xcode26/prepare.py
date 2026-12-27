"""Xcode 26 adapter. Run inside the disposable checkout from build.sh."""
import fnmatch
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


def project():
    folder = Path("Palladium.xcodeproj")
    source = (folder / "project.xcproj").read_text()
    number = re.search(r'"APP_BUILD":\s*"(\d+)"', source)[1]
    pbx = Path("Xcode26/project.pbxproj").read_text()
    pbx = re.sub(r"APP_BUILD = \d+;", f"APP_BUILD = {number};", pbx)
    for check in ("PRODUCT_NAME = Pricovery;", "PRODUCT_MODULE_NAME = Palladium;",
                  "PRODUCT_BUNDLE_IDENTIFIER = com.diddian.pricovery.ShareExtension;",
                  "APPICON_NAME = Pricovery;", f"APP_BUILD = {number};",
                  "PRODUCT_BUNDLE_IDENTIFIER = com.diddian.pricovery;"):
        if pbx.count(check) != 2:
            raise ValueError(check)
    for identifier in re.findall(r'"id": "([A-F0-9]{24})"', source):
        if identifier not in pbx:
            raise ValueError("Missing target or product: " + identifier)
    (folder / "project.pbxproj").write_text(pbx)
    (folder / "project.xcproj").rename("Xcode26/original.xcproj")


def fetch(url, dest, digest=None):
    subprocess.run(["curl", "--proto", "=https", "--proto-redir", "=https", "-fsSL",
                    "--retry", "3", "--max-time", "600", "-o", str(dest), url], check=True)
    if digest:
        h = hashlib.sha256()
        with dest.open("rb") as f:
            for chunk in iter(lambda: f.read(1048576), b""):
                h.update(chunk)
        if digest != "sha256:" + h.hexdigest():
            raise ValueError("Unexpected archive digest")


def dependency(name, repo, pattern, marker):
    target = Path("Frameworks") / name
    if (target / marker).exists():
        return
    with tempfile.TemporaryDirectory() as temp:
        base = Path(temp)
        archive = base / "archive"
        dest = base / "unpacked"
        dest.mkdir()
        if repo:
            meta = base / "release.json"
            fetch(f"https://api.github.com/repos/{repo}/releases/latest", meta)
            matches = [a for a in json.loads(meta.read_text())["assets"] if fnmatch.fnmatchcase(a["name"], pattern)]
            if len(matches) != 1 or not matches[0].get("digest"):
                raise ValueError(f"Expected one verifiable asset for {repo} {pattern}")
            asset = matches[0]
            print("Preparing", asset["name"], flush=True)
            fetch(asset["browser_download_url"], archive, asset["digest"])
        else:
            fetch("https://github.com/quickjs-ng/quickjs/archive/refs/tags/v0.16.2.tar.gz", archive,
                  "sha256:97c80625b26775a4c7ca618c004d4ea24cf99cbf867e4eba78bd927a8b23d106")
        if pattern.endswith(".zip"):
            subprocess.run(["ditto", "-x", "-k", archive, dest], check=True)
        else:
            subprocess.run(["tar", "-xzf", archive, "-C", dest], check=True)
        roots = [p for p in (dest, *dest.rglob("*")) if p.is_dir() and (p / marker).is_file()]
        if not roots:
            raise ValueError("Missing " + marker)
        shutil.copytree(min(roots, key=lambda x: len(x.parts)), target, symlinks=True, dirs_exist_ok=True)


def dependencies():
    dependency("QuickJS", None, ".tar.gz", "quickjs.c")
    header = "ios-arm64/Python.framework/Headers/patchlevel.h"
    dependency("Python.xcframework", "beeware/Python-Apple-support", "*iOS-support*.tar.gz", header)
    if not re.search(r'#define\s+PY_VERSION\s+"3\.15\.', (Path("Frameworks/Python.xcframework") / header).read_text()):
        raise ValueError("The embedded runtime requires Python 3.15")
    for package in ("SwiftFFmpeg-iOS", "SwiftCurlCffi-iOS"):
        dependency(package, "tfourj/" + package, package + ".zip", "Package.swift")


if __name__ == "__main__":
    {"--project": project, "--dependencies": dependencies}[sys.argv[1]]()
