"""Offline regression tests for Pricovery's URL and format policies."""
import ast
import pathlib
import unittest
import urllib.parse
import contextlib
import io
import json
import os
import tempfile

SOURCE = pathlib.Path(__file__).resolve().parents[2] / "Palladium/Services/Python/palladium_ytdlp/ytdlp.py"
tree = ast.parse(SOURCE.read_text())
functions = [x for x in tree.body if isinstance(x, ast.FunctionDef) and (x.name.startswith("_discover_") or x.name in ("_preview_thumbnail_url", "pricovery_discover"))]
scope = {"urllib": urllib}
exec(compile(ast.Module(body=functions, type_ignores=[]), str(SOURCE), "exec"), scope)

class DiscoveryTests(unittest.TestCase):
    def test_build11_tile_preference(self):
        image = scope["_discover_artwork"]
        original = "https://cdn.test/large.jpg"
        tile = "https://cdn.test/small.webp"
        row = {"thumbnail":original,"thumbnails":[{"width":384,"height":480,"url":tile},
            {"width":4096,"height":3840,"url":original},{"width":448,"height":448,"url":"javascript:test"},
            {"width":448,"height":448,"url":"https://cdn.test/board.mhtml"}]}
        self.assertEqual(image(row),tile)
        self.assertEqual(image({"thumbnail":original}),original)
        self.assertEqual(image({"thumbnails":[{},None,{"url":tile}]}),tile)
        self.assertEqual(image({"thumbnail":original,"thumbnails":[{"width":32,"height":32,"url":tile}]}),original)

    def test_build11_stream_preferences(self):
        def streams(heights):
            return scope["_discover_variants"]({"formats":[
                {"height":n,"ext":"mp4","url":f"https://cdn.test/{n}.mp4"}
                for n in heights]})
        rows = streams([360,480,720,1080])
        choose = scope["_discover_streams"]
        for mode, first in [("auto",720),("saver",480),("higher",1080)]:
            urls=choose(rows,mode)
            self.assertEqual(len(urls),2)
            self.assertEqual(urls[0],f"https://cdn.test/{first}.mp4")
            self.assertEqual(choose(streams([720]),mode),["https://cdn.test/720.mp4"])
            self.assertEqual(choose([],mode),[])
        mixed=scope["_discover_variants"]({"formats":[
            {"url":"https://cdn.test/x.m3u8","protocol":"m3u8_native"},
            {"url":"https://cdn.test/f.mp4","ext":"mp4","height":1080},
            {"url":"https://cdn.test/video-only.mp4","ext":"mp4","height":2160,"acodec":"none"}]})
        self.assertEqual(choose(mixed,"higher"),["https://cdn.test/x.m3u8","https://cdn.test/f.mp4"])
        self.assertEqual(choose(streams([float('inf'),0]),"saver"),["https://cdn.test/0.mp4","https://cdn.test/inf.mp4"])

    def test_recognize_site_specific_cards_without_opening_them(self):
        class GenericIE:
            @classmethod
            def suitable(cls, url):
                return True
        class LocalIE:
            @classmethod
            def suitable(cls, url):
                return "/odd/" in url
        class BrokenIE:
            @classmethod
            def suitable(cls, url):
                raise ValueError()
        cards = ["https://s.test/odd/7", "https://s.test/other/8", "https://x.test/odd/9",
                 "https://s.test/odd/10?token=x", "https://s.test/odd/11", "https://s.test/odd/12#sub",
                 "https://s.test/logout/odd/13", "https://a@s.test/odd/14", "http://s.test/odd/15"]
        self.assertEqual(scope["_discover_recognize"]("https://s.test", cards, [GenericIE, BrokenIE, LocalIE]), [0,4])
        self.assertEqual(scope["_discover_recognize"]("https://s.test", cards, [GenericIE]), [])
        self.assertEqual(scope["_discover_recognize"]("https://s.test", cards*6, [LocalIE]), [0,4])

    def test_shorts_index_is_a_listing_and_keeps_real_post_ids(self):
        from unittest.mock import patch
        with patch.dict(scope, json=json, import_yt_dlp_with_plugins=lambda:self.fail("index sent to extractor")):
            root = json.loads(scope["pricovery_discover"]("https://m.youtube.com/shorts/"))
            self.assertEqual(root["items"], [])
            self.assertFalse(root["more"])
        link = "https://m.youtube.com/shorts/0abcdefghi1"
        watch = "https://www.youtube.com/watch?v=0abcdefghi1"
        self.assertEqual(scope["_discover_page_url"]({"webpage_url":watch, "url":link+"?a=b"}),link)
        self.assertEqual(scope["_discover_page_url"]({"webpage_url":watch, "url":"https://other.example/shorts/0abcdefghi1"}),watch)

    def test_short_identity_before_resolution_and_cache(self):
        from unittest.mock import patch
        canonical = "https://m.youtube.com/shorts/0abcdefghi1"
        request = canonical + "/?si=SECRET&list=PLdemo&index=4#next"
        metadata = {"id":"0abcdefghi1", "webpage_url":"https://www.youtube.com/watch?v=0abcdefghi1",
                    "original_url":canonical, "formats":[
                        {"url":"https://cdn.test/v.mp4", "ext":"mp4", "vcodec":"avc1", "acodec":"aac"},
                        {"url":"https://a.googlevideo.com/videoplayback?range=0-1000", "ext":"mp4"},
                        {"url":"https://cdn.test/video-only.mp4", "ext":"mp4", "acodec":"none"},
                        {"url":"https://cdn.test/protected.mp4", "ext":"mp4", "has_drm":True}]}
        calls = []

        class FakeDL:
            def __init__(self, options):
                self.options = options
            def __enter__(self):
                return self
            def __exit__(self, *args):
                return False
            def extract_info(self, url, download):
                calls.append((url, self.options["noplaylist"], download))
                return response

        class Module:
            YoutubeDL = FakeDL

        cache_calls = []
        with patch.dict(scope, os=os, json=json, contextlib=contextlib, TailBuffer=io.StringIO,
                        import_yt_dlp_with_plugins=lambda:Module,
                        runtime_default_options=lambda:{}, embedded_quickjs=contextlib.nullcontext,
                        _discover_cache=lambda *args:cache_calls.append(args)):
            response = metadata
            discover = scope["pricovery_discover"]
            data = json.loads(discover(request, resolve=True))
            self.assertEqual(data["streams"], ["https://cdn.test/v.mp4"])
            self.assertEqual(data["streams"], data["saverStreams"])
            self.assertEqual(data["streams"], data["higherStreams"])
            self.assertEqual(json.loads(discover(request))["items"][0]["url"], canonical)
            self.assertEqual(calls, [(canonical, True, False)] * 2)
            for wrong in ({"id":None}, {"id":"0abcdefghi2"}, {"entries":[metadata]},
                          {"webpage_url":"https://youtube.com/watch?v=0abcdefghi2"},
                          {"url":"https://m.youtube.com/shorts/0abcdefghi2"},
                          {"original_url":"https://www.youtube.com/embed/0abcdefghi2"}):
                response = dict(metadata, **wrong)
                for kwargs in ({}, {"resolve":True}, {"resolve":True, "cache_path":"never-write"}):
                    with self.subTest(wrong=wrong, kwargs=kwargs):
                        result = json.loads(discover(request, **kwargs))
                        self.assertEqual(set(result), {"error"})
                        self.assertIn("verify", result["error"])
                        self.assertNotIn("SECRET", result["error"])
            self.assertFalse(cache_calls)

    def test_only_observed_youtube_ids_determine_short_identity(self):
        source = scope["_discover_source"]
        post = "https://m.youtube.com/shorts/0abcdefghi1"
        self.assertEqual(source(post + "?feature=share", True), post)
        for invalid in (post + "x", post + "/other", post[:-1], post.replace(".com/", ".com:8080/")):
            self.assertFalse(source(invalid, True))
        for value in ("https://youtube.com.example.org/shorts/0abcdefghi1?x=y",
                      "https://example.test/shorts/0abcdefghi1?x=y",
                      "https://youtube.com/@channel/shorts?x=y",
                      "https://youtube.com/playlist?list=PLdemo"):
            self.assertEqual(source(value, True), value)
        self.assertFalse(scope["_discover_rows"]({"entries":[{"id":"0abcdefghi2","url":post}]}))
        self.assertFalse(scope["_discover_rows"]({"entries":[{"id":"0abcdefghi1", "url":post,
                         "webpage_url":"https://www.youtube.com/watch?v=0abcdefghi2"}]}))

    def test_shared_non_drm_hls_master_only(self):
        master = "https://cdn.example/a/master.m3u8"
        rows = [{"manifest_url":master, "url":master + "?a", "protocol":"m3u8_native", "acodec":"mp4a", "vcodec":"none"},
                {"manifest_url":master, "url":master + "?v", "protocol":"m3u8_native", "acodec":"none", "vcodec":"avc1"}]
        play = scope["_discover_playable"]
        self.assertEqual(play({"formats":rows}),master)
        self.assertEqual(play({"formats":[rows[0],dict(rows[1],has_drm=True)]}),"")
        self.assertEqual(play({"formats":[rows[0],dict(rows[1],manifest_url=master+"?other")]}),"")
        self.assertEqual(play({"formats":[dict(r,protocol="http_dash_segments") for r in rows]}),"")

    def test_six_source_flat_extraction_600_rows_without_network(self):
        class Offline:
            def __init__(self, options):
                self.options = options
            def __enter__(self):
                return self
            def __exit__(self, *args):
                return False
            def extract_info(self, url, download=False):
                assert not download and "cookiefile" not in self.options
                lo = self.options["playliststart"]
                hi = min(100, self.options["playlistend"])
                return {"webpage_url":url, "entries":[
                    {"original_url":url, "url":url+"?post="+str(i), "uploader_id":"evil_and_based",
                     "height":1280, "width":720, "tags":["orbits"], "is_live":i%10==0}
                    for i in range(lo,hi+1)]}
        class Module:
            YoutubeDL = Offline
        from unittest.mock import patch
        with patch.dict(scope, os=os, json=json, contextlib=contextlib, TailBuffer=io.StringIO,
                        import_yt_dlp_with_plugins=lambda:Module,
                        runtime_default_options=lambda:{}, embedded_quickjs=contextlib.nullcontext):
            seen = set()
            for site in range(6):
                url = f"https://site{site}.example/feed"
                posts = []
                for offset in range(0,100,30):
                    data = json.loads(scope["pricovery_discover"](url,page_offset=offset))
                    self.assertIsNone(data["error"])
                    self.assertEqual(data["more"],offset<90)
                    posts.extend(data["items"])
                self.assertEqual([x["url"] for x in posts],[url+"?post="+str(i) for i in range(1,101)])
                self.assertEqual(sum(row["live"] for row in posts),10)
                self.assertTrue(all(row["creator"]=="evil_and_based" for row in posts))
                seen.update(x["url"] for x in posts)
            self.assertEqual(len(seen),600)

    def test_playlist_uses_child_not_art_or_repeated_parent(self):
        parent = "https://cards.test/playlist?list=ABC"
        posts = [{"webpage_url":parent, "original_url":f"https://cards.test/i{n}.jpg",
                  "thumbnail":f"https://cards.test/i{n}.jpg", "url":f"https://cards.test/view/{n}"}
                  for n in range(13)]
        posts += [{"thumbnail":"https://cards.test/art", "url":"https://cards.test/art"}]
        rows = scope["_discover_rows"]({"entries": posts},parent)
        self.assertEqual([x["url"] for x in rows],[f"https://cards.test/view/{n}" for n in range(13)])
        self.assertEqual([x["thumbnail"] for x in rows],[f"https://cards.test/i{n}.jpg" for n in range(13)])

    def test_playlist_drops_artwork_list_urls_and_preserves_a_full_photo(self):
        listing = "https://site.test/playlists/science"
        cover = "https://cdn.site.test/assets/abc"
        poster = {"url": cover, "width": 540, "height": 720}
        post = "https://site.test/posts/22"
        photo = "https://site.test/photos/full.jpg"
        rows = scope["_discover_rows"]({"entries": [
            {"webpage_url": cover, "url": post, "thumbnails": [poster]},
            {"webpage_url": listing, "url": cover + "#poster", "thumbnails": [poster]},
            {"webpage_url": listing, "url": photo, "thumbnails": [poster]},
        ]}, listing)
        self.assertEqual([row["url"] for row in rows], [post, photo])

    def test_bad_optional_metadata_cannot_break_the_swift_batch(self):
        rows = scope["_discover_rows"]({"entries":[
            {"url":"https://example.test/a","width":True,"height":-1,"thumbnails":["unexpected"]},
            {"url":"https://example.test/b","width":10**50,"height":720,"thumbnails":123},
            {"url":"https://example.test/c","width":480,"height":800}]})
        self.assertEqual([(r["width"],r["height"]) for r in rows],[(None,None),(None,720),(480,800)])
        self.assertEqual(rows[0]["thumbnail"],"")

    def test_independent_playlist_identity_and_fields(self):
        parent="https://example.test/stream?sort=top"
        posts=[{"webpage_url":parent, "original_url":parent+"#nav", "url":f"https://example.test/p/{i}",
                "uploader_id":"evil_and_based","description":"  First shot  ", "tags":"science",
                "categories":42,"live_status":"is_live" if i==0 else "was_live"} for i in range(3)]
        rows=scope["_discover_rows"]({"entries":posts+[posts[0],{"original_url":parent}], "webpage_url":parent}, parent)
        self.assertEqual([r["url"] for r in rows],[p["url"] for p in posts])
        self.assertEqual([r["live"] for r in rows],[True,False,False])
        self.assertEqual((rows[0]["creator"],rows[0]["caption"],rows[0]["tags"]),("evil_and_based","First shot",["science"]))

    def test_permalink_over_signed_stream_and_shared_parent(self):
        parent="https://example.test/"
        direct="https://cdn.example.test/file.mp4?token=private"
        rows=scope["_discover_rows"]({"entries":[{"original_url":parent,"webpage_url":"https://example.test/p/42","url":direct},
             {"ie_key":"Youtube","id":"123","webpage_url":parent,"url":direct},{"original_url":parent}]},parent)
        self.assertEqual([r["url"] for r in rows],["https://example.test/p/42","https://www.youtube.com/watch?v=123"])

    def test_invalid_authority_and_variant_types(self):
        for url in ["https://@example.org/", "https://example.org:bad", "https://example.org:73737/"]:
            self.assertEqual(scope["_discover_http_url"](url),"")
        row={"url":"https://example.org/v.mp4","ext":"mp4","height":"HD"}
        self.assertEqual(scope["_discover_playable"](row),row["url"])

    def test_ignore_unusable_formats_before_url_work(self):
        class NoURLRead(dict):
            def get(self,key,*args):
                if key=="url":
                    raise AssertionError("Split tracks cannot be played. Do not parse them")
                return super().get(key,*args)
        self.assertEqual(scope["_discover_variants"]({"formats":[NoURLRead(vcodec="none"),NoURLRead(acodec="none")]}),[])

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

    def test_metadata_tags_preserved(self):
        rows = scope["_discover_rows"]({"entries": [{"url":"https://example.org/science","tags":["astronomy", "physics"],"categories":["education"]}]})
        self.assertEqual(rows[0]["tags"], ["astronomy", "physics", "education"])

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

    def test_no_keyword_search_substitution(self):
        for url in ["https://youtube.com", "https://www.youtube.com/", "https://m.youtube.com/shorts"]:
            self.assertEqual(scope["_discover_source"](url), url)
        video = "https://www.youtube.com/watch?v=abc"
        self.assertEqual(scope["_discover_source"](video), video)
        self.assertEqual(scope["_discover_source"]("https://youtube.com", resolve=True), "https://youtube.com")
        self.assertEqual(scope["_discover_source"]("https://youtube.com.example.org"), "https://youtube.com.example.org")

    def test_homepage_preserves_source(self):
        targets = []
        class FakeDL:
            def __init__(self, options): pass
            def __enter__(self): return self
            def __exit__(self, *args): return False
            def extract_info(self, url, download=False):
                targets.append(url)
                return {"entries": [{"id": "test1", "ie_key": "Youtube", "title": "Synthetic short"}]}
        class FakeModule:
            YoutubeDL = FakeDL
        scope.update(os=os, json=json, contextlib=contextlib, TailBuffer=io.StringIO,
                     import_yt_dlp_with_plugins=lambda: FakeModule,
                     runtime_default_options=lambda: {}, embedded_quickjs=contextlib.nullcontext)
        result = json.loads(scope["pricovery_discover"]("https://youtube.com"))
        self.assertEqual(targets, ["https://youtube.com"])
        self.assertEqual(result["items"][0]["url"], "https://www.youtube.com/watch?v=test1")

    def test_empty_webpage_is_not_a_clip(self):
        for info in ({}, {"title":"Home","webpage_url":"https://example.org/"}, {"entries":[]}):
            self.assertEqual(scope["_discover_rows"](info, "https://example.org/"), [])

    def test_page_bounds(self):
        self.assertEqual(scope["_discover_window"](0), (1,30))
        self.assertEqual(scope["_discover_window"](30), (31,60))
        self.assertEqual(scope["_discover_window"](-1), (1,30))

    def test_variants(self):
        for host in ("example.org", "media.example.net", "video.example.com"):
            url = "https://" + host + "/"
            formats = [{"url":url+"v.mp4","ext":"mp4","vcodec":"avc1","acodec":"aac"},
                       {"url":url+"v.mp4","ext":"mp4"},{"url":url+"x.m3u8","protocol":"m3u8_native"},
                       {"url":url+"drm.mp4","has_drm":True,"ext":"mp4"},
                       {"url":url+"silent.mp4","acodec":"none","ext":"mp4"}]
            self.assertEqual([x[0] for x in scope["_discover_variants"]({"formats":formats})], [url+"x.m3u8",url+"v.mp4"])
            self.assertEqual(scope["_discover_variants"]({"formats":formats,"has_drm":True}), [])

    def test_youtube_master_without_file_extension_requires_matched_tracks(self):
        manifest = "https://manifest.googlevideo.com/api/manifest/hls_playlist/test"
        audio = {"protocol": "m3u8_native", "manifest_url": manifest, "vcodec": "none", "acodec": "mp4a"}
        video = {"protocol": "m3u8_native", "manifest_url": manifest, "vcodec": "avc1", "acodec": "none"}
        variants = scope["_discover_variants"]
        self.assertEqual([url for url, _, _ in variants({"formats": [audio, video]})], [manifest])
        self.assertEqual(variants({"formats": [video]}), [])
        self.assertEqual(variants({"formats": [audio, dict(video, has_drm=True)]}), [])
        self.assertEqual(variants({"formats": [audio, dict(video, manifest_url=manifest + "/unrelated")]}), [])

    def test_exact_youtube_post_can_fall_back_to_native_video_without_audio(self):
        manifest = "https://cdn.example.org/fixture/"
        video = {"url": manifest + "video.mp4", "vcodec": "avc1", "acodec": "none", "ext": "mp4"}
        audio = {"url": manifest + "audio.m4a", "vcodec": "none", "acodec": "mp4a", "ext": "m4a"}
        formats = [video, audio, dict(video, url=manifest + "wrong.mp4", vcodec="vp9")]
        discover = scope["_discover_variants"]
        self.assertEqual(discover({"formats": formats}), [])
        self.assertEqual([url for url, _, _ in discover({"formats": formats}, allow_video_only=True)], [video["url"]])
        self.assertEqual(discover({"formats": formats, "has_drm": True}, allow_video_only=True), [])

    def test_temporary_file_limits_and_header_scope(self):
        import types
        from unittest.mock import patch
        class Response(io.BytesIO):
            headers = {"Content-Length": "5"}
        requests = []
        class Stub:
            def urlopen(self, request):
                requests.append(request)
                return Response(b"hello")
        fake = types.ModuleType("yt_dlp.networking")
        fake.Request = lambda url, headers: (url, headers)
        info = {"url":"https://cdn.example/v.mp4","ext":"mp4","http_headers":{"Authorization":"private","Referer":"https://example.org"}}
        with patch.dict("sys.modules", {"yt_dlp.networking": fake}), tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "clip.mp4"
            self.assertFalse(scope["_discover_cache"](Stub(), dict(info,filesize=30*1024*1024), path))
            self.assertFalse(scope["_discover_cache"](Stub(), dict(info,has_drm=True), path))
            self.assertFalse(path.exists())
            selected = {}
            self.assertTrue(scope["_discover_cache"](Stub(), info, path, selected))
            self.assertEqual(selected, {"stream":"https://cdn.example/v.mp4"})
            self.assertEqual(path.read_bytes(), b"hello")
            self.assertEqual(requests[0][1], {"Referer":"https://example.org"})

    def test_youtube_restricted_formats_are_not_compatibility_errors(self):
        from unittest.mock import patch

        class FakeDL:
            def __init__(self, _options): pass
            def __enter__(self): return self
            def __exit__(self, *args): return False
            def extract_info(self, _url, download=False): return info

        fake = type("FakeModule", (), {"YoutubeDL": FakeDL})
        post = "https://m.youtube.com/shorts/abcdefgh123"
        with patch.dict(scope, os=os, json=json, contextlib=contextlib, TailBuffer=io.StringIO,
                        import_yt_dlp_with_plugins=lambda: fake,
                        runtime_default_options=lambda: {}, embedded_quickjs=contextlib.nullcontext):
            for details in ({"has_drm": True}, {"availability": "needs_auth"},
                            {"formats": [{"has_drm": True}]}):
                info = {"id": "abcdefgh123", **details}
                result = json.loads(scope["pricovery_discover"](post, resolve=True))
                self.assertEqual(result["error"], "Playback is restricted.")
            info = {"id": "abcdefgh123", "formats": []}
            result = json.loads(scope["pricovery_discover"](post, resolve=True))
            self.assertEqual(result["error"], "No compatible stream.")

    def test_explicit_cookie_file_only(self):
        calls = []
        class FakeDL:
            def __init__(self, options):
                calls.append(options)
            def __enter__(self):
                return self
            def __exit__(self, *args):
                return False
            def extract_info(self, url, download=False):
                return {"webpage_url": url, "title": "Synthetic media"}
        class FakeModule:
            YoutubeDL = FakeDL
        scope.update(os=os, json=json, contextlib=contextlib, TailBuffer=io.StringIO,
                     import_yt_dlp_with_plugins=lambda: FakeModule,
                     runtime_default_options=lambda: {}, embedded_quickjs=contextlib.nullcontext)
        with tempfile.NamedTemporaryFile() as cookie:
            json.loads(scope["pricovery_discover"]("https://example.org", False, cookie.name))
            self.assertEqual(calls[-1]["cookiefile"], cookie.name)
            json.loads(scope["pricovery_discover"]("https://example.org", False))
            self.assertNotIn("cookiefile", calls[-1])
            json.loads(scope["pricovery_discover"]("https://example.org", False, cookie.name + ".missing"))
            self.assertNotIn("cookiefile", calls[-1])

if __name__ == "__main__":
    unittest.main()
