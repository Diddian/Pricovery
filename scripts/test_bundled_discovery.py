"""Run offline with the Python modules from an existing, trusted Pricovery IPA."""
import argparse
import ast
import contextlib
import io
import json
import os
from pathlib import Path
import socket
import sys
import types
import urllib.parse
from unittest.mock import patch
import zipfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("ipa", type=Path)
parser.add_argument("--verify-source", action="store_true", help="Require the IPA's Python sources to match this checkout")
args = parser.parse_args()
ipa = args.ipa.resolve(strict=True)
sys.path.insert(0, str(ipa) + "/Payload/Pricovery.app/python-packages")
import yt_dlp
from yt_dlp.globals import plugin_dirs
from yt_dlp.extractor import gen_extractor_classes
from yt_dlp.extractor.common import InfoExtractor

assert str(ipa) in yt_dlp.__file__
plugin_dirs.value = []  # Test the bundled handlers without importing any host plugins.
root = Path(__file__).resolve().parents[1]
source_dir = root / "Palladium/Services/Python"
src = source_dir / "palladium_ytdlp/ytdlp.py"
if args.verify_source:
    with zipfile.ZipFile(ipa) as archive:
        for path in (src, source_dir / "palladium_ytdlp/entrypoints.py", source_dir / "yt_dlp_flow.py"):
            assert archive.read("Payload/Pricovery.app/" + path.name) == path.read_bytes(), path.name
    print("PASS packaged extractor and bridge match this checkout")
functions = [fn for fn in ast.parse(src.read_text()).body if isinstance(fn,ast.FunctionDef)
             and (fn.name.startswith("_discover_") or fn.name in {"pricovery_discover","pricovery_recognize"})]
env = dict(urllib=urllib, json=json, os=os, contextlib=contextlib, TailBuffer=io.StringIO,
           runtime_default_options=lambda: {}, embedded_quickjs=contextlib.nullcontext)
exec(compile(ast.Module(body=functions,type_ignores=[]), str(src), "exec"), env)

class LocalPlaylistIE(InfoExtractor):
    _VALID_URL = r"https://fixture\.test/playlist\?list=(?P<id>[\w-]+)$"

    def _real_extract(self, url):
        total = int(self._match_id(url))
        return self.playlist_result((self.url_result(f'https://fixture.test/post/{n}',video_id=str(n),
                                     title=f'Card {n}',thumbnail=f'https://fixture.test/art/{n}.jpg')
                                     for n in range(1,total+1)),playlist_id=str(total),playlist_title='Fixture')

def local_downloader(options):
    ydl = yt_dlp.YoutubeDL(options,auto_init=False)
    ydl.add_info_extractor(LocalPlaylistIE())
    return ydl

def offline(*args,**kwargs):
    raise AssertionError("Unexpected network attempt")

with patch.object(socket.socket,"connect",offline),patch.object(socket,"getaddrinfo",offline):
    env["import_yt_dlp_with_plugins"] = lambda: types.SimpleNamespace(YoutubeDL=local_downloader)
    classes = gen_extractor_classes()
    print("Bundled yt-dlp",yt_dlp.version.__version__,len(classes),"classes")
    sources = {
        "m.youtube.com": "/shorts/0abcdefghi1", "www.youtube.com": "/@creator/shorts",
        "youtube.com": "/playlist?list=PL12345678901234567890123456789012",
        "vimeo.com":"/123456789", "www.tiktok.com":"/@creator/video/1234567890123456789",
        "www.instagram.com":"/reel/0abcdefghi1/", "www.reddit.com":"/r/space/comments/abc123/title/",
        "www.bilibili.com":"/video/BV1ab4y1H7jZ/", "www.dailymotion.com":"/video/x7a9abc"
    }
    for host,path in sources.items():
        page = "https://" + host + "/"
        urls = [page.rstrip("/") + path,"https://external.test"+path]
        assert json.loads(env["pricovery_recognize"](page,json.dumps(urls))) == [0],host
    for target in ("https://m.youtube.com/shorts","https://fixture.test/odd/7"):
        assert not env["_discover_recognize"](target.rsplit("/",1)[0],[target],classes)
    print("PASS 9 supported URL forms, bare Shorts and unknown links, origin isolation")
    for size in (6,9,30,31,75,120):
        posts = []
        for offset in range(0,size+1,30):
            result = json.loads(env["pricovery_discover"](f"https://fixture.test/playlist?list={size}",page_offset=offset))
            assert "items" in result,result
            posts.extend(row["url"] for row in result["items"])
            if not result["more"]:
                break
        assert posts == [f"https://fixture.test/post/{n}" for n in range(1,size+1)],(size,len(posts),posts[-2:])
        assert not result["more"]
        print("PASS real YoutubeDL with synthetic playlist",size,"posts to exhaustion")
