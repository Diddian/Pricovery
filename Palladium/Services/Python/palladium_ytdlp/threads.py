"""Resolve a video published by an exact public Threads post."""

import json
import re
from html.parser import HTMLParser
from urllib.parse import urlsplit, urlunsplit

_POST_PATH = re.compile(r"/(?:@[\w.]{1,60}/post|t)/(?P<id>[A-Za-z0-9_-]{5,32})/?", re.ASCII)
_THREADS_HOSTS = {"threads.net", "www.threads.net", "threads.com", "www.threads.com"}
_CDN_ROOTS = ("fbcdn.net", "cdninstagram.com")


def threads_post(value):
    try:
        parts = urlsplit(value)
        if (parts.scheme != "https" or parts.hostname not in _THREADS_HOSTS
                or parts.username is not None or parts.password is not None or parts.port is not None):
            return None
        match = _POST_PATH.fullmatch(parts.path)
        if match:
            return match["id"], urlunsplit(("https", parts.hostname, parts.path.rstrip("/"), "", ""))
    except (AttributeError, TypeError, ValueError):
        pass
    return None


def _asset_url(value, *, video=False):
    if not isinstance(value, str) or not value or len(value) > 4096:
        return None
    try:
        parts = urlsplit(value)
        if (parts.scheme != "https" or parts.username is not None or parts.password is not None
                or parts.port is not None or not parts.hostname or parts.fragment
                or not any(parts.hostname == root or parts.hostname.endswith("." + root) for root in _CDN_ROOTS)):
            return None
        if not video or parts.path.lower().endswith(".mp4"):
            return value
    except ValueError:
        pass
    return None


class _PostPage(HTMLParser):
    def __init__(self):
        super().__init__()
        self.meta = {}
        self.documents = []
        self.canonical = None
        self._data = None

    def handle_starttag(self, tag, attributes):
        attrs = dict(attributes)
        if tag == "meta":
            key = attrs.get("property") or attrs.get("name")
            value = attrs.get("content")
            if key and key.startswith("og:") and value:
                self.meta.setdefault(key, []).append(value)
        elif tag == "link" and attrs.get("rel") == "canonical":
            self.canonical = attrs.get("href")
        elif tag == "script" and len(self.documents) < 80 and (
            attrs.get("type") in ("application/json", "application/ld+json")
            or attrs.get("id") == "__NEXT_DATA__"
        ):
            self._data = []

    def handle_data(self, data):
        if self._data is not None:
            self._data.append(data)

    def handle_endtag(self, tag):
        if tag == "script" and self._data is not None:
            try:
                self.documents.append(json.loads("".join(self._data)))
            except (ValueError, RecursionError):
                pass
            self._data = None


def _description(post):
    caption = post.get("caption")
    value = caption.get("text") if isinstance(caption, dict) else caption
    return value.strip()[:3000] if isinstance(value, str) else None


def _video_formats(post):
    versions = post.get("video_versions")
    if not isinstance(versions, list):
        return []
    formats = {}
    for item in versions[:16]:
        if not isinstance(item, dict):
            continue
        url = _asset_url(item.get("url"), video=True)
        if not url or url in formats:
            continue
        row = {"url": url, "ext": "mp4", "format_id": f"mp4-{len(formats) + 1}"}
        for key in ("width", "height"):
            dimension = item.get(key)
            if type(dimension) is int and 0 < dimension <= 8192:
                row[key] = dimension
        formats[url] = row
    return list(formats.values())


def _post_video(post):
    choices = [(post, _video_formats(post))]
    carousel = post.get("carousel_media")
    if isinstance(carousel, list):
        choices.extend((item, _video_formats(item)) for item in carousel[:24] if isinstance(item, dict))
    videos = [(item, formats) for item, formats in choices if formats]
    return videos[0] if len(videos) == 1 else (None, [])


def threads_media(html, target):
    """Use only the requested post's structured media or its verified Open Graph video."""
    identity = threads_post(target)
    if not identity or not isinstance(html, str) or len(html) > 8_000_000:
        return None
    code, canonical = identity
    page = _PostPage()
    page.feed(html)
    declared = [page.canonical, *page.meta.get("og:url", ())]
    declared_ids = {match[0] for value in declared if (match := threads_post(value))}
    if declared_ids and declared_ids != {code}:
        return None

    result = None
    pending = list(reversed(page.documents))
    for _ in range(60_000):
        if not pending:
            break
        node = pending.pop()
        if isinstance(node, dict):
            if node.get("code") == code or node.get("shortcode") == code:
                video, formats = _post_video(node)
                if formats:
                    assets = {item["url"] for item in formats}
                    if result and assets.isdisjoint(item["url"] for item in result["formats"]):
                        return None
                    if result is None or len(formats) > len(result["formats"]):
                        images = video.get("image_versions2")
                        thumbs = images.get("candidates") if isinstance(images, dict) else None
                        thumbnail = next((url for image in (thumbs or []) if isinstance(image, dict)
                                          and (url := _asset_url(image.get("url")))), None)
                        user = node.get("user")
                        result = {"formats": formats, "description": _description(node), "thumbnail": thumbnail,
                                  "uploader": user.get("username") if isinstance(user, dict) else None}
                elif isinstance(node.get("carousel_media"), list) and sum(
                    bool(_video_formats(item)) for item in node["carousel_media"][:24] if isinstance(item, dict)
                ) > 1:
                    return None
            pending.extend(reversed(list(node.values())[:500]))
        elif isinstance(node, list):
            pending.extend(reversed(node[:500]))
    if result is None and declared_ids == {code}:
        videos = {url for key in ("og:video:secure_url", "og:video:url", "og:video")
                  for value in page.meta.get(key, ()) if (url := _asset_url(value, video=True))}
        if len(videos) == 1:
            thumbnail = next((url for image in page.meta.get("og:image", ()) if (url := _asset_url(image))), None)
            result = {"formats": [{"url": videos.pop(), "ext": "mp4", "format_id": "mp4"}],
                      "thumbnail": thumbnail, "description": next(iter(page.meta.get("og:description", ())), None)}
    if result:
        title = next(iter(page.meta.get("og:title", ())), None) or result.get("description") or "Threads post"
        result.update(id=code, webpage_url=canonical, title=title.strip()[:200])
    return result


def register_threads_extractor():
    """Add the local fallback before Generic, leaving native and user extractors first."""
    try:
        from yt_dlp.extractor import import_extractors
        from yt_dlp.extractor.common import InfoExtractor
        from yt_dlp.globals import extractors
        from yt_dlp.utils import ExtractorError
    except ImportError:
        return
    import_extractors()
    registry = extractors.value
    if "PalladiumThreadsIE" in registry:
        return

    class PalladiumThreadsIE(InfoExtractor):
        IE_NAME = "palladium:threads"
        _VALID_URL = (
            r"https://(?:www\.)?threads\.(?:com|net)/(?:@[\w.]{1,60}/post|t)/"
            r"(?P<id>[A-Za-z0-9_-]{5,32})/?(?:[?#].*)?$"
        )

        def _real_extract(self, url):
            identity = threads_post(url)
            if not identity:
                raise ExtractorError("Use an exact Threads post URL", expected=True)
            code, target = identity
            page, response = self._download_webpage_handle(target, code)
            landed = threads_post(response.url)
            result = threads_media(page, target) if landed and landed[0] == code else None
            if not result:
                raise ExtractorError("This Threads post did not publish one verifiable video", expected=True)
            return result

    generic = registry.pop("GenericIE", None)
    registry["PalladiumThreadsIE"] = PalladiumThreadsIE
    if generic is not None:
        registry["GenericIE"] = generic
