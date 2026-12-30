"""Run offline with the actual Python modules from a trusted Pricovery IPA."""

import argparse
import contextlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import socket
import sys
import tempfile
from unittest.mock import patch
import zipfile


ROOT = Path(__file__).resolve().parents[1]
APP = "Payload/Pricovery.app/"
SCRIPTS = ROOT / "Palladium/Services/Python"


def staged_paths():
    source = (SCRIPTS / "PythonScripts.swift").read_text()
    inventory = source.split("private static let stagedPythonFiles", 1)[1].split("static let ytDlpScriptURL", 1)[0]
    return re.findall(r'"((?:palladium_ytdlp/[^"]+|yt_dlp_flow)\.py)"', inventory)


def bundled_resource(archive, name):
    flat = APP + name
    paths = archive.namelist()
    if paths.count(flat) == 1:
        return archive.read(flat)
    candidates = [path for path in paths if path.startswith(APP)
                  and not path.startswith((APP + "python-packages/", APP + "Frameworks/", APP + "PlugIns/"))
                  and PurePosixPath(path).name == name]
    if len(candidates) != 1:
        raise ValueError(f"Expected one app resource named {name}, found {len(candidates)}")
    return archive.read(candidates[0])


def stage_scripts(archive, target, verify_source):
    resources = {relative: SCRIPTS / relative for relative in staged_paths()}
    resources["ManagedPipPackages.txt"] = ROOT / "Palladium/Resources/ManagedPipPackages.txt"
    resources["PrivacyInfo.xcprivacy"] = ROOT / "Palladium/PrivacyInfo.xcprivacy"
    for relative, source in resources.items():
        data = bundled_resource(archive, source.name)
        if verify_source and data != source.read_bytes():
            raise ValueError(f"Packaged resource differs from checkout: {relative}")
        destination = target / relative
        destination.parent.mkdir(exist_ok=True, parents=True)
        destination.write_bytes(data)


def offline(*args, **kwargs):
    raise AssertionError("Unexpected network attempt")


def verify_downloaders(ipa, staged):
    sys.path[:0] = [str(staged), str(ipa) + "/" + APP + "python-packages"]
    with patch.dict(os.environ, {"PALLADIUM_MANAGED_PIP_PACKAGES": str(staged / "ManagedPipPackages.txt"),
                                 "PALLADIUM_PLUGINS_DIR": ""}):
        import yt_dlp
        from yt_dlp.extractor import gen_extractor_classes
        from yt_dlp.extractor.common import InfoExtractor
        from yt_dlp.globals import plugin_dirs
        from palladium_ytdlp import ytdlp
        from palladium_ytdlp.threads import register_threads_extractor

        assert str(ipa) in yt_dlp.__file__
        assert str(staged) in ytdlp.__file__
        plugin_dirs.value = []
        register_threads_extractor()

        class LocalPlaylistIE(InfoExtractor):
            _VALID_URL = r"https://fixture\.test/playlist\?list=(?P<id>[\w-]+)$"

            def _real_extract(self, url):
                total = int(self._match_id(url))
                entries = (self.url_result(f"https://fixture.test/post/{n}", video_id=str(n),
                                           title=f"Card {n}", thumbnail=f"https://fixture.test/art/{n}.jpg")
                           for n in range(1, total + 1))
                return self.playlist_result(entries, playlist_id=str(total), playlist_title="Fixture")

        classes = gen_extractor_classes()
        threads_url = "https://www.threads.com/@example/post/Fixture12"
        threads = next(handler for handler in classes if handler.suitable(threads_url))
        assert threads.__name__ != "GenericIE"
        asset = "https://scontent.example.fbcdn.net/example.mp4"
        threads_markup = (
            '<script type="application/json">'
            + json.dumps({"code": "Fixture12", "video_versions": [{"url": asset}]})
            + "</script>"
        )

        def fixture_downloader(options):
            downloader = yt_dlp.YoutubeDL(options, auto_init=False)
            downloader.add_info_extractor(LocalPlaylistIE())
            downloader.add_info_extractor(threads())
            return downloader

        with (
            patch.object(socket.socket, "connect", offline),
            patch.object(socket, "getaddrinfo", offline),
            patch.object(ytdlp, "runtime_default_options", return_value={}),
            patch.object(ytdlp, "embedded_quickjs", contextlib.nullcontext),
            patch.object(ytdlp, "import_yt_dlp_with_plugins", return_value=type("Fixture", (), {
                "YoutubeDL": staticmethod(fixture_downloader),
            })),
        ):
            print("Bundled yt-dlp", yt_dlp.version.__version__, len(classes), "classes")
            sources = {
                "m.youtube.com": "/shorts/0abcdefghi1", "www.youtube.com": "/@creator/shorts",
                "youtube.com": "/playlist?list=PL12345678901234567890123456789012",
                "vimeo.com": "/123456789", "www.tiktok.com": "/@creator/video/1234567890123456789",
                "www.instagram.com": "/reel/0abcdefghi1/", "www.reddit.com": "/r/space/comments/abc123/title/",
                "www.bilibili.com": "/video/BV1ab4y1H7jZ/", "www.dailymotion.com": "/video/x7a9abc",
                "www.threads.com": "/@example/post/Fixture12",
            }
            for host, path in sources.items():
                page = "https://" + host + "/"
                urls = [page.rstrip("/") + path, "https://external.test" + path]
                assert json.loads(ytdlp.pricovery_recognize(page, json.dumps(urls))) == [0], host
            for target in ("https://m.youtube.com/shorts", "https://fixture.test/odd/7"):
                assert not ytdlp._discover_recognize(target.rsplit("/", 1)[0], [target], classes)
            print("PASS exact URL recognition and origin isolation")
            with patch.object(threads, "_download_webpage_handle",
                              return_value=(threads_markup, type("Response", (), {"url": threads_url})())):
                assert json.loads(ytdlp.pricovery_discover(threads_url, resolve=True))["streams"] == [asset]
            print("PASS packaged Threads extractor resolves the exact post offline")
            for size in (6, 9, 30, 31, 75, 120):
                posts = []
                for offset in range(0, size + 1, 30):
                    result = json.loads(ytdlp.pricovery_discover(
                        f"https://fixture.test/playlist?list={size}", page_offset=offset))
                    assert "items" in result, result
                    posts.extend(row["url"] for row in result["items"])
                    if not result["more"]:
                        break
                assert posts == [f"https://fixture.test/post/{n}" for n in range(1, size + 1)], (size, len(posts))
                assert not result["more"]
                print("PASS packaged discovery with", size, "playlist posts")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ipa", type=Path)
    parser.add_argument("--verify-source", action="store_true", help="Require all staged Python resources to match this checkout")
    args = parser.parse_args()
    ipa = args.ipa.resolve(strict=True)
    with tempfile.TemporaryDirectory() as directory:
        staged = Path(directory)
        with zipfile.ZipFile(ipa) as archive:
            stage_scripts(archive, staged, args.verify_source)
        verify_downloaders(ipa, staged)


if __name__ == "__main__":
    main()
