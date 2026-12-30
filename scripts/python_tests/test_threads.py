import importlib.util
import json
from types import SimpleNamespace
import unittest
from unittest import mock

from scripts.python_tests import helpers  # noqa: F401

from palladium_ytdlp.threads import register_threads_extractor, threads_media, threads_post


POST = "https://www.threads.com/@example/post/C0dE1234"
LEGACY = "https://www.threads.net/@example/post/C0dE1234"
VIDEO = "https://scontent.example.fbcdn.net/v/primary.mp4?token=fixture"
REPLY = "https://scontent.example.fbcdn.net/v/reply.mp4"


def fixture(*posts):
    return '<script type="application/json">' + json.dumps({"items": posts}) + "</script>"


def video(code, path):
    return {"code": code, "video_versions": [{"url": path, "width": 720, "height": 1280}]}


class ThreadsTests(unittest.TestCase):
    def test_exact_urls_require_a_supported_host(self):
        self.assertEqual(threads_post(LEGACY + "?xmt=tracking#comment"), ("C0dE1234", LEGACY))
        self.assertEqual(threads_post("https://threads.net/t/C0dE1234"), ("C0dE1234", "https://threads.net/t/C0dE1234"))
        for url in (POST.replace("www.threads.com", "threads.com.example"),
                    POST.replace("https:", "http:"), POST.replace("www.", "user@www."),
                    POST.replace(".com", ".com:443"), "https://www.threads.com/@example"):
            self.assertIsNone(threads_post(url))

    def test_requested_post_excludes_replies_and_thumbnails(self):
        selected = video("C0dE1234", VIDEO)
        selected["caption"] = {"text": "The original post"}
        selected["image_versions2"] = {"candidates": [{"url": "https://scontent.example.fbcdn.net/v/still.jpg"}]}
        result = threads_media(fixture(video("Reply123", REPLY), selected), POST)
        self.assertEqual([item["url"] for item in result["formats"]], [VIDEO])
        self.assertEqual(result["title"], "The original post")
        self.assertTrue(result["thumbnail"].endswith(".jpg"))
        self.assertEqual(result["webpage_url"], POST)

    def test_photo_carousel_with_one_video(self):
        post = {"shortcode": "C0dE1234", "carousel_media": [
            {"image_versions2": {"candidates": []}}, video("Carousel7", VIDEO)]}
        self.assertEqual(threads_media(fixture(post), POST)["formats"][0]["url"], VIDEO)
        post["carousel_media"].append(video("Carousel8", REPLY))
        self.assertIsNone(threads_media(fixture(post), POST))

    def test_bad_optional_thumbnail_metadata_keeps_the_video(self):
        for metadata in (None, True, 42, "not a list", {"url": VIDEO}, [False, 42, {"url": None}]):
            with self.subTest(metadata=metadata):
                post = video("C0dE1234", VIDEO)
                post["image_versions2"] = {"candidates": metadata}
                result = threads_media(fixture(post), POST)
                self.assertEqual(result["formats"][0]["url"], VIDEO)
                self.assertIsNone(result["thumbnail"])

    def test_open_graph_cannot_hide_ambiguous_structured_media(self):
        post = video("C0dE1234", VIDEO)
        post["carousel_media"] = [video("Carousel7", REPLY)]
        og = f'<link rel="canonical" href="{POST}"><meta property="og:video" content="{VIDEO}">'
        self.assertIsNone(threads_media(fixture(post) + og, POST))

    def test_conflicting_canonical_documents_are_rejected(self):
        conflict = POST.replace("C0dE1234", "Other123")
        html = fixture(video("C0dE1234", VIDEO))
        html += f'<link rel="canonical" href="{conflict}"><link rel="canonical" href="{POST}">'
        self.assertIsNone(threads_media(html, POST))

    def test_never_uses_another_post_or_conflicting_streams(self):
        self.assertIsNone(threads_media(fixture(video("Reply123", REPLY)), POST))
        self.assertIsNone(threads_media(fixture(video("C0dE1234", VIDEO), video("C0dE1234", REPLY)), POST))
        for url in ("https://fbcdn.net.attacker.test/video.mp4", VIDEO.replace("https:", "http:")):
            self.assertIsNone(threads_media(fixture(video("C0dE1234", url)), POST))

    def test_open_graph_requires_an_exact_canonical_post(self):
        og = f'<meta property="og:url" content="{LEGACY}"><meta property="og:video" content="{VIDEO}">'
        self.assertEqual(threads_media(og, POST)["formats"][0]["url"], VIDEO)
        self.assertIsNone(threads_media(og.replace("C0dE1234", "Other123"), POST))
        self.assertIsNone(threads_media(f'<meta property="og:video" content="{VIDEO}">', POST))

    @unittest.skipUnless(importlib.util.find_spec("yt_dlp"), "bundled yt-dlp required")
    def test_real_downloader_registry_format_resolution_and_redirect_guard(self):
        import yt_dlp
        from yt_dlp.extractor import gen_extractor_classes

        register_threads_extractor()
        handler = next(cls for cls in gen_extractor_classes() if cls.suitable(POST))
        self.assertNotEqual(handler.__name__, "GenericIE")
        options = {"quiet": True, "skip_download": True}
        html = fixture(video("C0dE1234", VIDEO))
        with mock.patch.object(handler, "_download_webpage_handle", return_value=(html, SimpleNamespace(url=POST))):
            with yt_dlp.YoutubeDL(options) as dl:
                info = dl.extract_info(LEGACY, download=False)
            self.assertEqual(info["url"], VIDEO)
            self.assertEqual(info["webpage_url"], LEGACY)
            from palladium_ytdlp.ytdlp import pricovery_discover
            self.assertEqual(json.loads(pricovery_discover(LEGACY, resolve=True))["streams"], [VIDEO])
        with mock.patch.object(handler, "_download_webpage_handle", return_value=(
            html, SimpleNamespace(url=POST.replace("C0dE1234", "Other123")))):
            with yt_dlp.YoutubeDL(options) as dl, self.assertRaisesRegex(
                yt_dlp.utils.DownloadError, "did not publish one verifiable video"
            ):
                dl.extract_info(LEGACY, download=False)
