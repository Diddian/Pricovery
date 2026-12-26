"""Offline regression tests for Pricovery's URL and format policies."""
import ast
import pathlib
import unittest
import urllib.parse

SOURCE = pathlib.Path(__file__).resolve().parents[2] / "Palladium/Services/Python/palladium_ytdlp/ytdlp.py"
tree = ast.parse(SOURCE.read_text())
functions = [x for x in tree.body if isinstance(x, ast.FunctionDef) and (x.name.startswith("_discover_") or x.name == "_preview_thumbnail_url")]
scope = {"urllib": urllib}
exec(compile(ast.Module(body=functions, type_ignores=[]), str(SOURCE), "exec"), scope)

class DiscoveryTests(unittest.TestCase):
    def test_flat_playlist_deduplicates_and_limits(self):
        rows = scope["_discover_rows"]({"entries": [
            {"id": "abc", "ie_key": "Youtube", "title": "First"},
            {"id": "abc", "ie_key": "Youtube", "title": "Duplicate"},
            {"url": "javascript:alert(1)"},
            {"url": "https://example.org/video/2"},
        ]}, limit=2)
        self.assertEqual([x["url"] for x in rows], ["https://www.youtube.com/watch?v=abc", "https://example.org/video/2"])

    def test_portrait_dimensions_preserved(self):
        rows = scope["_discover_rows"]({"entries": [{"url":"https://example.org/reel/1","width":720,"height":1280}]})
        self.assertEqual((rows[0]["width"], rows[0]["height"]), (720, 1280))

    def test_rejects_credentials_and_non_http(self):
        for value in ["file:///tmp/private", "https://user:pass@example.org", "data:text/html,hi"]:
            self.assertEqual(scope["_discover_http_url"](value), "")

    def test_rejects_drm_and_split_audio_video(self):
        formats = [
            {"url":"https://example.org/ok.mp4","vcodec":"avc1.42","acodec":"mp4a","ext":"mp4"},
            {"url":"https://example.org/video.mp4","vcodec":"avc1.42","acodec":"none","ext":"mp4"},
            {"url":"https://example.org/drm.mp4","vcodec":"avc1.42","acodec":"mp4a","ext":"mp4","has_drm":True},
        ]
        self.assertEqual(scope["_discover_playable"]({"formats": formats}), "https://example.org/ok.mp4")
        self.assertEqual(scope["_discover_playable"]({"formats": formats[1:]}), "")

if __name__ == "__main__":
    unittest.main()
