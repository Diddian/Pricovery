import contextlib
import json
import os
import re
import runpy
import sys
import traceback
import urllib.parse

from .args import (
    apply_post_processing_args,
    build_embed_subtitle_args,
    build_output_args,
    build_preset_args,
    build_sponsorblock_args,
    parse_custom_args,
    parse_extra_args,
    parse_preset_args_map,
    strip_checkbox_owned_download_args,
)
from .ffmpeg_bridge import (
    SwiftFFmpegBridge,
    YTDLPFFmpegBridgeAdapter,
    is_cancel_requested,
    patch_ytdlp_for_swiftffmpeg,
)
from .files import detect_downloaded_files
from .packages import (
    build_missing_package_install_specs,
    build_pip_install_args,
    collect_versions,
    ensure_pip_entrypoint,
    is_package_installed,
    parse_package_source,
    runtime_package_names,
)
from .patching import apply_youtube_patches
from .plugins import import_yt_dlp_with_plugins, plugin_dir_args, prepare_plugin_imports
from .quickjs_bridge import embedded_quickjs, runtime_default_args, runtime_default_options
from .runtime import raise_if_cancel_requested
from .shared import TailBuffer, Tee, open_live_log_stream
from .threads import register_threads_extractor, threads_post
from .video_conversion import codec_aware_video_conversion, parse_video_conversion_settings


PLAYLIST_PROGRESS_PREFIX = "[palladium][playlist-progress] "


IMAGE_EXTENSIONS = {"avif", "bmp", "gif", "heic", "heif", "jpeg", "jpg", "png", "tif", "tiff", "webp"}


def should_inspect_embedded_playlist(download_url, download_preset):
    """Identify album-style pages that can expose duplicate HTML5 embeds."""
    if str(download_preset or "").strip() == "images":
        return False
    try:
        parsed = urllib.parse.urlparse(str(download_url or "").strip())
        host = (parsed.hostname or "").lower().removeprefix("www.")
        # Album-style pages exposing duplicate HTML5 embeds use a short
        # `/a/<id>` path. Keep this generic so the downloader has no
        # service-specific source dependency.
        return bool(host) and parsed.path.lower().startswith("/a/")
    except Exception:
        return False


def _entry_extension(entry):
    extension = str((entry or {}).get("ext") or "").lower().lstrip(".")
    if extension:
        return extension
    media_url = str((entry or {}).get("url") or "").strip()
    try:
        return os.path.splitext(urllib.parse.urlparse(media_url).path)[1].lower().lstrip(".")
    except Exception:
        return ""


def _resolved_media_identity(entry):
    """Return stable direct-media URLs without using the shared webpage URL."""
    direct_url = str((entry or {}).get("url") or "").strip()
    if direct_url and _entry_extension(entry) not in IMAGE_EXTENSIONS:
        return ("url", direct_url)

    format_urls = sorted({
        str(item.get("url") or "").strip()
        for item in ((entry or {}).get("formats") or [])
        if isinstance(item, dict) and str(item.get("url") or "").strip()
    })
    return ("formats", tuple(format_urls)) if format_urls else None


@contextlib.contextmanager
def filter_embedded_playlist_entries(enabled):
    """Filter a discovered playlist inside the existing yt-dlp invocation.

    Avoiding a separate metadata preflight is important on iOS: a second
    in-process network/extractor pass can trigger CoreSimulator SQLite tracking
    assertions on beta runtimes.
    """
    if not enabled:
        yield
        return

    import yt_dlp

    original = yt_dlp.YoutubeDL.process_ie_result
    seen_resolved_media = set()

    def filtered_process_ie_result(downloader, ie_result, download=True, extra_info=None):
        if isinstance(ie_result, dict) and ie_result.get("_type") in {"playlist", "multi_video"}:
            raw_entries = ie_result.get("entries")
            if raw_entries is not None:
                entries = list(raw_entries)
                seen_urls = set()
                filtered_entries = []
                for index, entry in enumerate(entries, start=1):
                    entry = entry or {}
                    if _entry_extension(entry) in IMAGE_EXTENSIONS:
                        print(f"[palladium] excluding image playlist entry {index} from video mode")
                        continue

                    media_url = str(entry.get("url") or entry.get("webpage_url") or "").strip()
                    identity = media_url or str(entry.get("id") or "").strip() or f"index:{index}"
                    if identity in seen_urls:
                        print(f"[palladium] excluding duplicate playlist entry {index}")
                        continue
                    seen_urls.add(identity)
                    filtered_entries.append(entry)

                if len(filtered_entries) != len(entries):
                    ie_result = dict(ie_result)
                    ie_result["entries"] = filtered_entries
                    print(
                        f"[palladium] embedded playlist filtered: "
                        f"{len(entries)} -> {len(filtered_entries)} item(s)"
                    )
        elif isinstance(ie_result, dict) and ie_result.get("_type", "video") == "video":
            if _entry_extension(ie_result) in IMAGE_EXTENSIONS:
                print("[palladium][playlist-skip-image] excluding resolved image from video mode")
                return None

            identity = _resolved_media_identity(ie_result)
            if identity is not None:
                if identity in seen_resolved_media:
                    print("[palladium][playlist-skip-duplicate] excluding repeated resolved media")
                    return None
                seen_resolved_media.add(identity)
        return original(downloader, ie_result, download=download, extra_info=extra_info)

    yt_dlp.YoutubeDL.process_ie_result = filtered_process_ie_result
    try:
        yield
    finally:
        yt_dlp.YoutubeDL.process_ie_result = original


def resolve_picker_formats(downloader, info):
    """Resolve each video with audio using yt-dlp's already sorted format list."""
    source_formats = info.get("formats") or []
    resolved_formats = []
    for item in source_formats:
        format_id = str(item.get("format_id") or "").strip()
        video_codec = str(item.get("vcodec") or "none").lower()
        audio_codec = str(item.get("acodec") or "none").lower()
        if not format_id or (video_codec == "none" and audio_codec == "none"):
            continue

        if video_codec != "none" and audio_codec == "none":
            # Keep the existing preference for M4A audio with Photos-compatible
            # video. yt-dlp decides the audio ID and container, including fallback.
            prefers_m4a = (
                str(item.get("ext") or "").lower() in {"mp4", "mov", "m4v"}
                and video_codec.startswith(("avc1", "avc3", "h264", "hvc1", "hev1", "hevc", "h265"))
            )
            selector = f"{format_id}+bestaudio/{format_id}"
            if prefers_m4a:
                selector = f"{format_id}+bestaudio[ext=m4a]/{selector}"
            selected = downloader._select_formats(source_formats, downloader.build_format_selector(selector))
            if not selected:
                continue
            resolved_formats.append(selected[0])
        else:
            resolved_formats.append(item)
    return resolved_formats


def list_yt_dlp_formats(download_url, cookie_file_path=""):
    """Return source rows as in -F, with resolved download selections alongside."""
    output = TailBuffer()
    try:
        yt_dlp = import_yt_dlp_with_plugins()

        options = {
            **runtime_default_options(),
            "quiet": True,
            "no_warnings": True,
            "skip_download": True,
            "listformats": True,
            "check_formats": False,
            "noplaylist": True,
            "nocheckcertificate": True,
        }
        cookie_path = str(cookie_file_path or "").strip()
        if cookie_path and os.path.isfile(cookie_path):
            options["cookiefile"] = cookie_path

        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            with embedded_quickjs(), yt_dlp.YoutubeDL(options) as downloader:
                info = downloader.extract_info(str(download_url).strip(), download=False)
                resolved_formats = resolve_picker_formats(downloader, info)

        formats = []
        for item in resolved_formats:
            # A merge's size can include only the known audio size, and its note
            # combines video and audio labels. Display the original -F row instead.
            source = next((
                stream for stream in item.get("requested_formats") or []
                if stream.get("vcodec") not in (None, "", "none")
            ), item)
            format_id = str(source.get("format_id") or "").strip()
            if not format_id:
                continue
            audio = next((
                stream for stream in item.get("requested_formats") or [item]
                if stream.get("acodec") not in (None, "", "none")
            ), None)
            formats.append({
                "id": format_id,
                "extension": str(source.get("ext") or "").strip(),
                "resolution": str(source.get("resolution") or "").strip(),
                "width": source.get("width"),
                "height": source.get("height"),
                "fps": source.get("fps"),
                "video_bitrate": source.get("vbr"),
                "audio_bitrate": source.get("abr"),
                "video_codec": str(source.get("vcodec") or "").strip(),
                "audio_codec": str(source.get("acodec") or "").strip(),
                "filesize": source.get("filesize") or source.get("filesize_approx"),
                "filesize_is_approximate": not source.get("filesize") and bool(source.get("filesize_approx")),
                "note": str(source.get("format_note") or "").strip(),
                "download_id": str(item.get("format_id") or "").strip(),
                "output_extension": str(item.get("ext") or "").strip(),
                "selected_audio_codec": str(item.get("acodec") or "").strip(),
                "selected_audio": {
                    "id": str(audio.get("format_id") or ""),
                    "extension": str(audio.get("ext") or ""),
                    "codec": str(audio.get("acodec") or ""),
                    "filesize": audio.get("filesize") or audio.get("filesize_approx"),
                    "filesize_is_approximate": not audio.get("filesize") and bool(audio.get("filesize_approx")),
                } if audio else None,
                "has_thumbnail": bool(info.get("thumbnails")),
            })

        return json.dumps({
            "success": True,
            "title": str(info.get("title") or "").strip(),
            "formats": formats,
            "output": output.getvalue(),
            "error_message": None,
        })
    except BaseException as error:
        traceback.print_exc(file=output)
        return json.dumps({
            "success": False,
            "title": "",
            "formats": [],
            "output": output.getvalue(),
            "error_message": str(error),
        })


def _preview_thumbnail_url(info):
    thumbnail = str(info.get("thumbnail") or "").strip()
    if thumbnail:
        return thumbnail
    # yt-dlp sorts thumbnails from worst to best, so prefer the last usable one.
    for item in reversed(info.get("thumbnails") or []):
        url = str((item or {}).get("url") or "").strip()
        if url:
            return url
    return ""


def _preview_file_size(info):
    """Return (bytes, is_approximate) for yt-dlp's default selection."""
    selected = info.get("requested_formats") or [info]
    total = 0
    approximate = False
    for item in selected:
        exact = item.get("filesize")
        estimate = item.get("filesize_approx")
        if exact:
            total += int(exact)
        elif estimate:
            total += int(estimate)
            approximate = True
        else:
            return None, False
    return (total, approximate) if total > 0 else (None, False)


# Previews only need metadata, so skip YouTube's player JS challenges and the
# HLS/DASH manifests. Title, length, thumbnail, and sizes do not depend on them.
PREVIEW_EXTRACTOR_ARGS = {"youtube": {"player_skip": ["js"], "skip": ["hls", "dash"]}}


def preview_format_options(yt_dlp, download_preset="", preset_args_json="", extra_args_text=""):
    """Return the format selection a download with this preset would use.

    Mirrors the preset and extra-argument handling in run_yt_dlp_flow so the
    preview size matches the chosen preset. Returns ({}, False) when no preset
    is given or the arguments cannot be parsed, keeping yt-dlp's defaults.
    """
    download_preset = str(download_preset or "").strip()
    if not download_preset:
        return {}, False
    selected_args = parse_preset_args_map(preset_args_json).get(download_preset, "")
    if selected_args:
        preset_args = parse_custom_args(selected_args)
    elif download_preset == "custom":
        preset_args = []
    else:
        preset_args = build_preset_args(download_preset)
    preset_args = strip_checkbox_owned_download_args(preset_args)
    extra_args = strip_checkbox_owned_download_args(parse_extra_args(extra_args_text))
    try:
        parsed = yt_dlp.parse_options(["--ignore-config", *preset_args, *extra_args]).ydl_opts
    except BaseException:
        traceback.print_exc()
        return {}, False

    options = {key: parsed[key] for key in ("format", "format_sort", "format_sort_force") if parsed.get(key)}
    # Extracted audio is re-encoded, so the source stream size is only an estimate.
    extracts_audio = any(pp.get("key") == "FFmpegExtractAudio" for pp in parsed.get("postprocessors") or [])
    return options, extracts_audio


def preview_yt_dlp_link(
    download_url,
    cookie_file_path="",
    download_playlist=False,
    download_preset="",
    preset_args_json="",
    extra_args_text="",
):
    """Return lightweight link details shown before a download starts."""
    output = TailBuffer()
    try:
        yt_dlp = import_yt_dlp_with_plugins()

        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            format_options, extracts_audio = preview_format_options(
                yt_dlp, download_preset, preset_args_json, extra_args_text
            )

        options = {
            **format_options,
            **runtime_default_options(),
            "js_runtimes": {},
            "extractor_args": PREVIEW_EXTRACTOR_ARGS,
            "quiet": True,
            "no_warnings": True,
            "skip_download": True,
            "check_formats": False,
            "noplaylist": not bool(download_playlist),
            "extract_flat": "in_playlist",
            "nocheckcertificate": True,
        }
        cookie_path = str(cookie_file_path or "").strip()
        if cookie_path and os.path.isfile(cookie_path):
            options["cookiefile"] = cookie_path

        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            with yt_dlp.YoutubeDL(options) as downloader:
                info = downloader.extract_info(str(download_url).strip(), download=False) or {}

        is_playlist = info.get("_type") == "playlist" or "entries" in info
        entries = list(info.get("entries") or []) if is_playlist else []
        entry_count = (info.get("playlist_count") or len(entries)) if is_playlist else None
        file_size, file_size_is_approximate = (None, False) if is_playlist else _preview_file_size(info)
        file_size_is_approximate = file_size_is_approximate or (file_size is not None and extracts_audio)
        thumbnail = _preview_thumbnail_url(info)
        if not thumbnail and entries:
            thumbnail = _preview_thumbnail_url(entries[0] or {})
        duration = info.get("duration")

        return json.dumps({
            "success": True,
            "title": str(info.get("title") or "").strip(),
            "uploader": str(info.get("uploader") or info.get("channel") or "").strip(),
            "site": str(info.get("extractor_key") or info.get("extractor") or "").strip(),
            "duration": float(duration) if isinstance(duration, (int, float)) and duration > 0 else None,
            "thumbnail": thumbnail,
            "filesize": file_size,
            "filesize_is_approximate": file_size_is_approximate,
            "is_playlist": is_playlist,
            "entry_count": entry_count,
            "output": output.getvalue(),
            "error_message": None,
        })
    except BaseException as error:
        traceback.print_exc(file=output)
        return json.dumps({
            "success": False,
            "output": output.getvalue(),
            "error_message": str(error),
        })


class PlaylistProgressCollector:
    playlist_title_pattern = re.compile(r"^\[download\] Downloading playlist: (?P<title>.+)$")
    playlist_count_pattern = re.compile(
        r"^\[(?:youtube:tab|download)\].*Downloading (?P<count>\d+) items? of (?P<total>\d+)$"
    )
    playlist_item_pattern = re.compile(r"^\[download\] Downloading item (?P<index>\d+) of (?P<total>\d+)$")
    item_url_pattern = re.compile(r"^\[[^\]]+\] Extracting URL: (?P<url>.+)$")
    destination_pattern = re.compile(r"^\[(?:download|ExtractAudio)\] Destination: (?P<path>.+)$")

    def __init__(self, live_log_stream=None):
        self.live_log_stream = live_log_stream
        self.pending_line = ""
        self.playlist_title = None
        self.playlist_expected_count = None
        self.playlist_completed_count = 0
        self.playlist_failed_count = 0
        self.playlist_failed_items = []
        self.failed_item_records = []
        self.current_item_index = None
        self.current_item_title = None
        self.current_item_url = None
        self.current_item_paths = set()
        self.current_item_had_error = False
        self.current_item_error_line = None
        self.current_item_skipped = False
        self.is_playlist_run = False
        self.last_emitted_payload = None
        self.suspend_tracking = False

    def write(self, data):
        text = str(data)
        if not text:
            return 0

        if self.suspend_tracking:
            return len(text)

        normalized = text.replace("\r\n", "\n").replace("\r", "\n")
        combined = self.pending_line + normalized
        lines = combined.split("\n")
        if normalized.endswith("\n"):
            self.pending_line = ""
        else:
            self.pending_line = lines.pop() if lines else combined

        for line in lines:
            self._handle_line(line.strip())

        return len(text)

    def flush(self):
        return None

    def finalize(self, cancelled=False):
        if self.pending_line:
            self._handle_line(self.pending_line.strip())
            self.pending_line = ""
        self._finalize_current_item(aborted=cancelled)

    def result_kind(self, success, cancelled):
        if cancelled:
            return "cancelled"

        if not self.is_playlist_run:
            return "success" if success else "error"

        completed = self.playlist_completed_count
        failed = self.playlist_failed_count

        if completed > 0 and failed > 0:
            return "partial"
        if completed > 0 and failed == 0:
            return "success"
        return "error"

    def snapshot(self, result_kind=None):
        return {
            "playlist_title": self.playlist_title,
            "playlist_expected_count": self.playlist_expected_count,
            "playlist_completed_count": self.playlist_completed_count,
            "playlist_failed_count": self.playlist_failed_count,
            "playlist_failed_items": list(self.playlist_failed_items),
            "current_item_index": self.current_item_index,
            "current_item_title": self.current_item_title,
            "result_kind": result_kind,
        }

    def _handle_line(self, line):
        if not line:
            return

        playlist_title_match = self.playlist_title_pattern.match(line)
        if playlist_title_match:
            self.is_playlist_run = True
            self.playlist_title = playlist_title_match.group("title").strip() or None
            self._emit()
            return

        playlist_count_match = self.playlist_count_pattern.match(line)
        if playlist_count_match:
            self.is_playlist_run = True
            self.playlist_expected_count = int(playlist_count_match.group("total"))
            self._emit()
            return

        playlist_item_match = self.playlist_item_pattern.match(line)
        if playlist_item_match:
            self._finalize_current_item()
            self.is_playlist_run = True
            self.current_item_index = int(playlist_item_match.group("index"))
            self.playlist_expected_count = int(playlist_item_match.group("total"))
            self.current_item_title = None
            self.current_item_url = None
            self.current_item_paths = set()
            self.current_item_had_error = False
            self.current_item_error_line = None
            self._emit()
            return

        item_url_match = self.item_url_pattern.match(line)
        if item_url_match and self.current_item_index is not None:
            self.current_item_url = item_url_match.group("url").strip() or None
            return

        destination_match = self.destination_pattern.match(line)
        if destination_match and self.current_item_index is not None:
            path = destination_match.group("path").strip()
            if path:
                self.current_item_paths.add(path)
                guessed_title = self._title_from_path(path)
                if guessed_title:
                    self.current_item_title = guessed_title
                    self._emit()
            return

        if line.startswith("ERROR:") and self.current_item_index is not None:
            self.current_item_had_error = True
            self.current_item_error_line = line
            self._emit()

        if line.startswith(("[palladium][playlist-skip-duplicate]", "[palladium][playlist-skip-image]")):
            self.current_item_skipped = True
            if self.playlist_expected_count is not None:
                self.playlist_expected_count = max(
                    self.playlist_completed_count,
                    self.playlist_expected_count - 1,
                )
            self._emit()

    def _finalize_current_item(self, aborted=False):
        if self.current_item_index is None:
            return

        if not aborted and not self.current_item_skipped:
            has_output = any(self._path_exists(path) for path in self.current_item_paths)
            if has_output:
                self.playlist_completed_count += 1
            else:
                self._record_failed_item()

        self.current_item_index = None
        self.current_item_title = None
        self.current_item_url = None
        self.current_item_paths = set()
        self.current_item_had_error = False
        self.current_item_error_line = None
        self.current_item_skipped = False
        self._emit()

    def retry_candidates(self):
        return [dict(record) for record in self.failed_item_records if self._is_thumbnail_failure(record.get("error_line"))]

    def mark_retry_success(self, item_index):
        updated_records = []
        removed_count = 0
        for record in self.failed_item_records:
            if record.get("index") == item_index:
                removed_count += 1
                continue
            updated_records.append(record)

        if removed_count == 0:
            return

        self.failed_item_records = updated_records
        self.playlist_failed_count = max(0, self.playlist_failed_count - removed_count)
        self.playlist_completed_count += removed_count
        self._rebuild_failed_items()
        self._emit()

    def mark_retry_failed(self, item_index, error_line):
        for record in self.failed_item_records:
            if record.get("index") != item_index:
                continue
            if error_line:
                record["error_line"] = error_line
            break
        self._rebuild_failed_items()
        self._emit()

    def _record_failed_item(self):
        self.playlist_failed_count += 1
        failed_label = self.current_item_title or f"Item {self.current_item_index}"
        if self.current_item_error_line:
            failed_label = f"{failed_label}: {self.current_item_error_line}"
        self.playlist_failed_items.append(failed_label)
        self.failed_item_records.append({
            "index": self.current_item_index,
            "title": self.current_item_title,
            "url": self.current_item_url,
            "error_line": self.current_item_error_line,
        })

    def _rebuild_failed_items(self):
        labels = []
        for record in self.failed_item_records:
            failed_label = record.get("title") or f"Item {record.get('index')}"
            if record.get("error_line"):
                failed_label = f"{failed_label}: {record['error_line']}"
            labels.append(failed_label)
        self.playlist_failed_items = labels

    def _is_thumbnail_failure(self, error_line):
        if not error_line:
            return False
        lower = error_line.lower()
        return (
            "thumbnail" in lower
            or "thumbnails" in lower
            or "embed-thumbnail" in lower
            or "convert-thumbnails" in lower
            or ".webp" in lower
            or ".png" in lower
        )

    def set_tracking_suspended(self, suspended):
        self.suspend_tracking = bool(suspended)

    def _emit(self):
        if self.live_log_stream is None:
            return

        payload = self.snapshot()
        encoded_payload = json.dumps(payload, ensure_ascii=False, sort_keys=True)
        if encoded_payload == self.last_emitted_payload:
            return

        self.last_emitted_payload = encoded_payload
        try:
            self.live_log_stream.write(f"{PLAYLIST_PROGRESS_PREFIX}{encoded_payload}\n")
            self.live_log_stream.flush()
        except Exception:
            pass

    def _path_exists(self, path):
        try:
            return os.path.isfile(path) and os.path.getsize(path) > 0
        except Exception:
            return False

    def _title_from_path(self, path):
        file_name = os.path.splitext(os.path.basename(path))[0].strip()
        if not file_name:
            return None

        cleaned = re.sub(r"^\d+\s+-\s+", "", file_name).strip()
        return cleaned or file_name


def without_thumbnail_download_args(download_behavior_args):
    result = []
    skip_next = False
    for arg in download_behavior_args:
        if skip_next:
            skip_next = False
            continue
        if arg == "--convert-thumbnails":
            skip_next = True
            continue
        if arg == "--embed-thumbnail":
            continue
        result.append(arg)
    return result


def extract_last_error_line(output):
    lines = [line.strip() for line in str(output).splitlines() if line.strip().startswith("ERROR:")]
    return lines[-1] if lines else None

def run_retry_without_thumbnails(
    retry_candidate,
    download_url,
    run_output_dir,
    cache_dir,
    download_playlist,
    output_args,
    download_behavior_args,
    preset_args,
    extra_args,
    bridge_adapter,
    conversion_settings=None,
):
    item_index = retry_candidate.get("index")
    if item_index is None:
        return False, "ERROR: retry skipped because playlist item index was missing"

    retry_behavior_args = without_thumbnail_download_args(download_behavior_args)
    retry_url = download_url
    retry_args = [
        "yt-dlp",
        "-v",
        "--no-check-certificate",
        "--remote-components",
        "ejs:github",
        *runtime_default_args(),
        *plugin_dir_args(),
        "--cache-dir",
        cache_dir if cache_dir else os.path.join(".", ".cache"),
        "--force-overwrites",
        "--no-continue",
        "-P",
        run_output_dir if run_output_dir else ".",
        *output_args,
        *retry_behavior_args,
        *preset_args,
        *extra_args,
    ]

    if download_playlist:
        retry_args.extend(["--playlist-items", str(item_index)])
    retry_args.append(retry_url)

    sys.argv = retry_args
    try:
        with (
            embedded_quickjs(),
            patch_ytdlp_for_swiftffmpeg(bridge_adapter),
            codec_aware_video_conversion(conversion_settings),
        ):
            if threads_post(retry_url):
                register_threads_extractor()
            runpy.run_module("yt_dlp", run_name="__main__", alter_sys=True)
        return True, None
    except SystemExit as exc:
        if exc.code in (None, 0):
            return True, None
        return False, f"ERROR: retry without thumbnails failed with exit code {exc.code}"
    except Exception:
        traceback.print_exc()
        return False, extract_last_error_line(traceback.format_exc()) or "ERROR: retry without thumbnails failed"

def run_yt_dlp_flow(
    download_url_override=None,
    download_preset_override=None,
    preset_args_json_override=None,
    extra_args_override=None,
    download_playlist_override=None,
    download_subtitles_override=None,
    embed_thumbnail_override=None,
    auto_retry_failed_downloads_override=None,
    subtitle_language_pattern_override=None,
    cookie_file_path_override=None,
    run_output_dir_override=None,
    live_log_fd_override=None,
    package_source_json_override=None,
    post_processing_json_override=None,
    filename_export_preset_override=None,
    custom_filename_template_override=None,
    sponsorblock_remove_override=None,
    embed_subtitles_override=None,
):
    output = TailBuffer()
    console_stdout = sys.__stdout__ if sys.__stdout__ is not None else None
    console_stderr = sys.__stderr__ if sys.__stderr__ is not None else None
    pip_attempted = False
    pip_exit_code = None
    yt_exit_code = None
    downloaded_paths = []
    primary_downloaded_path = None
    cancelled = False
    success = False
    if download_url_override is None:
        download_url = os.environ.get("PALLADIUM_DOWNLOAD_URL", "").strip()
    else:
        download_url = str(download_url_override).strip()

    if download_preset_override is None:
        download_preset = os.environ.get("PALLADIUM_DOWNLOAD_PRESET", "auto_video").strip()
    else:
        download_preset = str(download_preset_override).strip()
    if preset_args_json_override is None:
        preset_args_json = os.environ.get("PALLADIUM_PRESET_ARGS_JSON", "").strip()
    else:
        preset_args_json = str(preset_args_json_override).strip()
    if extra_args_override is None:
        extra_args_text = os.environ.get("PALLADIUM_EXTRA_ARGS", "").strip()
    else:
        extra_args_text = str(extra_args_override).strip()
    if filename_export_preset_override is None:
        filename_export_preset = os.environ.get("PALLADIUM_FILENAME_EXPORT_PRESET", "default").strip()
    else:
        filename_export_preset = str(filename_export_preset_override).strip()
    if custom_filename_template_override is None:
        custom_filename_template = os.environ.get("PALLADIUM_CUSTOM_FILENAME_TEMPLATE", "")
    else:
        custom_filename_template = str(custom_filename_template_override)
    if sponsorblock_remove_override is None:
        sponsorblock_remove = os.environ.get("PALLADIUM_SPONSORBLOCK_REMOVE", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        sponsorblock_remove = bool(sponsorblock_remove_override)
    if embed_subtitles_override is None:
        embed_subtitles = os.environ.get("PALLADIUM_EMBED_SUBTITLES", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        embed_subtitles = bool(embed_subtitles_override)
    if download_playlist_override is None:
        download_playlist = os.environ.get("PALLADIUM_DOWNLOAD_PLAYLIST", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        download_playlist = bool(download_playlist_override)
    if download_subtitles_override is None:
        download_subtitles = os.environ.get("PALLADIUM_DOWNLOAD_SUBTITLES", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        download_subtitles = bool(download_subtitles_override)
    if embed_thumbnail_override is None:
        embed_thumbnail = os.environ.get("PALLADIUM_EMBED_THUMBNAIL", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        embed_thumbnail = bool(embed_thumbnail_override)
    if auto_retry_failed_downloads_override is None:
        auto_retry_failed_downloads = os.environ.get("PALLADIUM_AUTO_RETRY_FAILED_DOWNLOADS", "").strip().lower() in ("1", "true", "yes", "on")
    else:
        auto_retry_failed_downloads = bool(auto_retry_failed_downloads_override)
    if subtitle_language_pattern_override is None:
        subtitle_language_pattern = os.environ.get("PALLADIUM_SUBTITLE_LANGUAGE_PATTERN", "en").strip() or "en"
    else:
        subtitle_language_pattern = str(subtitle_language_pattern_override).strip() or "en"
    if subtitle_language_pattern == "en.*":
        subtitle_language_pattern = "en"
    if cookie_file_path_override is None:
        cookie_file_path = os.environ.get("PALLADIUM_COOKIE_FILE_PATH", "").strip()
    else:
        cookie_file_path = str(cookie_file_path_override).strip()
    downloads_dir = os.environ.get("PALLADIUM_DOWNLOADS", "").strip()
    if run_output_dir_override is None:
        run_output_dir = os.environ.get("PALLADIUM_RUN_OUTPUT_DIR", "").strip() or downloads_dir
    else:
        run_output_dir = str(run_output_dir_override).strip() or downloads_dir
    install_target = os.environ.get("PALLADIUM_PYTHON_PACKAGES")
    cache_dir = os.environ.get("PALLADIUM_CACHE_DIR", "").strip()
    cancel_file_path = os.environ.get("PALLADIUM_CANCEL_FILE", "").strip()
    live_log_stream = open_live_log_stream(live_log_fd_override)
    package_source = parse_package_source(package_source_json_override)
    playlist_progress = PlaylistProgressCollector(live_log_stream=live_log_stream)

    with contextlib.redirect_stdout(Tee(output, console_stdout, live_log_stream, playlist_progress)), contextlib.redirect_stderr(Tee(output, console_stderr, live_log_stream, playlist_progress)):
        argv_backup = sys.argv[:]
        cwd_backup = os.getcwd()
        try:
            os.environ["PYTHONIOENCODING"] = "utf-8"
            if install_target:
                os.makedirs(install_target, exist_ok=True)
                if install_target not in sys.path:
                    sys.path.insert(0, install_target)
                print(f"[palladium] package install target: {install_target}")
            if downloads_dir:
                os.makedirs(downloads_dir, exist_ok=True)
                print(f"[palladium] download target: {downloads_dir}")
            if run_output_dir:
                os.makedirs(run_output_dir, exist_ok=True)
                print(f"[palladium] run output target: {run_output_dir}")
            if cache_dir:
                os.makedirs(cache_dir, exist_ok=True)
                print(f"[palladium] cache target: {cache_dir}")

            missing_runtime_packages = []
            configured_runtime_packages = runtime_package_names(package_source)
            for package_name in configured_runtime_packages:
                print(f"[palladium] checking {package_name} package metadata")
                installed, version, source = is_package_installed(
                    package_name,
                    install_target=install_target,
                )
                if installed:
                    print(f"[palladium] {package_name} already installed ({version} via {source})")
                else:
                    missing_runtime_packages.append(package_name)
                    print(f"[palladium] {package_name} package missing")

            if missing_runtime_packages:
                raise_if_cancel_requested(cancel_file_path, "[palladium] cancellation requested before pip install")
                pip_attempted = True
                pip_main = ensure_pip_entrypoint(install_target)
                if pip_main is not None:
                    packages = build_missing_package_install_specs(
                        missing_runtime_packages,
                        package_source,
                    )

                    try:
                        raise_if_cancel_requested(cancel_file_path, "[palladium] cancellation requested before pip install")
                        pip_args = build_pip_install_args(
                            packages,
                            install_target=install_target,
                            allow_prereleases=bool(package_source.get("allow_prereleases")),
                            index_url=package_source.get("index_url"),
                        )
                        if packages:
                            pip_result = pip_main(pip_args)
                            pip_exit_code = 0 if pip_result is None else int(pip_result)
                            print(f"[palladium] pip exit code: {pip_exit_code}")
                        else:
                            pip_exit_code = 1
                            print("[palladium] no package specs available for install")
                    except Exception:
                        pip_exit_code = 1
                        print("[palladium] pip install failed")
                        traceback.print_exc()
                else:
                    pip_exit_code = 1

                installed_versions = collect_versions(
                    install_target=install_target,
                    allow_cache_fallback=False,
                    package_source=package_source,
                )
                for package_name in configured_runtime_packages:
                    print(
                        f"[palladium] {package_name} after install: "
                        f"{installed_versions.get(package_name, 'not installed')}"
                    )

            raise_if_cancel_requested(cancel_file_path, "[palladium] cancellation requested before youtube patches")
            apply_youtube_patches(install_target, package_source.get("patch_mode"))
            plugin_dir = prepare_plugin_imports()
            if plugin_dir:
                print(f"[palladium] yt-dlp plugin folder: {plugin_dir}")

            if not download_url:
                print("[palladium] no URL provided")
                yt_exit_code = 1
            elif is_cancel_requested(cancel_file_path):
                print("[palladium] cancellation requested before run")
                cancelled = True
                yt_exit_code = 130
            else:
                print(f"[palladium] running yt-dlp -v {download_url}")

            if download_url:
                raise_if_cancel_requested(cancel_file_path, "[palladium] cancellation requested before bridge startup")
                bridge = None
                bridge_adapter = None
                try:
                    bridge = SwiftFFmpegBridge()
                    bridge_adapter = YTDLPFFmpegBridgeAdapter(bridge, cancel_file_path=cancel_file_path)
                    print("[palladium][ffmpeg-bridge] bridge loaded")
                    print("[palladium][ffmpeg-bridge] startup probes skipped")
                except Exception as bridge_error:
                    print(f"[palladium] swift ffmpeg bridge error: {bridge_error}")
                    traceback.print_exc()
                    yt_exit_code = 1

                if yt_exit_code != 1:
                    if run_output_dir:
                        os.chdir(run_output_dir)

                    if is_cancel_requested(cancel_file_path):
                        print("[palladium] cancellation requested before yt-dlp start")
                        cancelled = True
                        yt_exit_code = 130

                    if yt_exit_code is None:
                        preset_args_map = parse_preset_args_map(preset_args_json)
                        selected_args = preset_args_map.get(download_preset, "")
                        if selected_args:
                            preset_args = parse_custom_args(selected_args)
                            print(f"[palladium] preset args override: {download_preset}")
                        elif download_preset == "custom":
                            preset_args = []
                            print("[palladium] preset: custom (no args)")
                        else:
                            preset_args = build_preset_args(download_preset)
                        preset_args = strip_checkbox_owned_download_args(preset_args)
                        extra_args = strip_checkbox_owned_download_args(parse_extra_args(extra_args_text))
                        preset_args, extra_args = apply_post_processing_args(
                            preset_args, extra_args, post_processing_json_override
                        )
                        conversion_settings = parse_video_conversion_settings(post_processing_json_override)
                        raise_if_cancel_requested(cancel_file_path, "[palladium] cancellation requested before yt-dlp invocation")
                        output_args = build_output_args(
                            filename_export_preset,
                            custom_filename_template,
                            download_playlist,
                            preset_args,
                            extra_args,
                        )
                        download_behavior_args = []
                        filter_embedded_entries = should_inspect_embedded_playlist(download_url, download_preset)
                        if not output_args:
                            print("[palladium] custom output template detected")

                        if not download_playlist:
                            download_behavior_args.append("--no-playlist")

                        if download_subtitles:
                            download_behavior_args.extend(["--write-subs", "--write-auto-subs"])
                            if subtitle_language_pattern == "all":
                                download_behavior_args.append("--all-subs")
                            else:
                                download_behavior_args.extend(["--sub-langs", subtitle_language_pattern])

                            embed_subtitle_args = build_embed_subtitle_args(
                                embed_subtitles, download_preset, preset_args, extra_args
                            )
                            if embed_subtitle_args:
                                print("[palladium] embedding subtitles")
                                download_behavior_args.extend(embed_subtitle_args)

                        if embed_thumbnail:
                            download_behavior_args.extend(["--convert-thumbnails", "png", "--embed-thumbnail"])

                        sponsorblock_args = build_sponsorblock_args(
                            sponsorblock_remove, download_preset, preset_args, extra_args
                        )
                        if sponsorblock_args:
                            print(f"[palladium] sponsorblock remove: {sponsorblock_args[-1]}")
                            download_behavior_args.extend(sponsorblock_args)

                        if cookie_file_path:
                            if os.path.isfile(cookie_file_path):
                                print(f"[palladium] using cookie file: {cookie_file_path}")
                                download_behavior_args.extend(["--cookies", cookie_file_path])
                            else:
                                print(f"[palladium] cookie file missing, ignoring: {cookie_file_path}")

                        sys.argv = [
                            "yt-dlp",
                            "-v",
                            "--no-check-certificate",
                            "--remote-components",
                            "ejs:github",
                            *runtime_default_args(),
                            *plugin_dir_args(),
                            "--cache-dir",
                            cache_dir if cache_dir else os.path.join(downloads_dir if downloads_dir else ".", ".cache"),
                            "-P",
                            run_output_dir if run_output_dir else ".",
                            *output_args,
                            *download_behavior_args,
                            *preset_args,
                            *extra_args,
                            download_url,
                        ]

                        try:
                            with (
                                embedded_quickjs(cancel_file_path),
                                patch_ytdlp_for_swiftffmpeg(bridge_adapter),
                                codec_aware_video_conversion(conversion_settings),
                                filter_embedded_playlist_entries(filter_embedded_entries),
                            ):
                                if threads_post(download_url):
                                    register_threads_extractor()
                                runpy.run_module("yt_dlp", run_name="__main__", alter_sys=True)
                            yt_exit_code = 0
                        except KeyboardInterrupt:
                            cancelled = True
                            yt_exit_code = 130
                            print("[palladium] yt-dlp cancelled by user")
                        except SystemExit as exc:
                            if exc.code is None:
                                yt_exit_code = 0
                            elif isinstance(exc.code, int):
                                yt_exit_code = exc.code
                            else:
                                print(f"[palladium] unexpected SystemExit code: {exc.code}")
                                yt_exit_code = 1
                        except Exception:
                            print("[palladium] yt-dlp execution failed")
                            traceback.print_exc()
                            yt_exit_code = 1

                        if (
                            not cancelled
                            and auto_retry_failed_downloads
                            and embed_thumbnail
                            and download_playlist
                            and playlist_progress.failed_item_records
                        ):
                            retry_candidates = playlist_progress.retry_candidates()
                            for candidate in retry_candidates:
                                item_index = candidate.get("index")
                                item_title = candidate.get("title") or f"item {item_index}"
                                print(f"[palladium] retrying playlist item without thumbnails: {item_title}")
                                playlist_progress.set_tracking_suspended(True)
                                retry_success, retry_error = run_retry_without_thumbnails(
                                    retry_candidate=candidate,
                                    download_url=download_url,
                                    run_output_dir=run_output_dir,
                                    cache_dir=cache_dir,
                                    download_playlist=download_playlist,
                                    output_args=output_args,
                                    download_behavior_args=download_behavior_args,
                                    preset_args=preset_args,
                                    extra_args=extra_args,
                                    bridge_adapter=bridge_adapter,
                                    conversion_settings=conversion_settings,
                                )
                                playlist_progress.set_tracking_suspended(False)
                                if retry_success:
                                    print(f"[palladium] retry without thumbnails succeeded: {item_title}")
                                    playlist_progress.mark_retry_success(item_index)
                                else:
                                    print(f"[palladium] retry without thumbnails failed: {item_title}")
                                    if retry_error:
                                        print(retry_error)
                                    playlist_progress.mark_retry_failed(item_index, retry_error)

            if not cancelled and yt_exit_code is not None:
                try:
                    scan_dir = run_output_dir if run_output_dir else downloads_dir if downloads_dir else os.getcwd()
                    downloaded_paths, primary_downloaded_path = detect_downloaded_files(scan_dir)
                    if downloaded_paths:
                        print(f"[palladium] downloaded files detected: {len(downloaded_paths)}")
                        if primary_downloaded_path:
                            print(f"[palladium] primary downloaded file: {primary_downloaded_path}")
                        if yt_exit_code != 0:
                            print(
                                f"[palladium] keeping yt-dlp exit code {yt_exit_code} "
                                "because download or postprocessing failed"
                            )
                    else:
                        print("[palladium] downloaded files not detected")
                except Exception:
                    print("[palladium] unable to detect downloaded files")
                    traceback.print_exc()
        except KeyboardInterrupt:
            cancelled = True
            if yt_exit_code is None:
                yt_exit_code = 130
            print("[palladium] download flow cancelled by user")
        except BaseException:
            print("[palladium] unable to execute yt_dlp as __main__")
            traceback.print_exc()
            yt_exit_code = 1
        finally:
            sys.argv = argv_backup
            try:
                os.chdir(cwd_backup)
            except Exception:
                pass
            if live_log_stream is not None:
                try:
                    live_log_stream.flush()
                except Exception:
                    pass

        playlist_progress.finalize(cancelled=cancelled)
        success = (pip_exit_code in (None, 0)) and (yt_exit_code == 0) and not cancelled
        result_kind = playlist_progress.result_kind(success, cancelled)
        if result_kind == "partial":
            success = True
        print(f"[palladium] flow success: {success}")

    final_result_kind = playlist_progress.result_kind(success, cancelled)
    return json.dumps({
        "pip_attempted": pip_attempted,
        "pip_exit_code": pip_exit_code,
        "yt_exit_code": yt_exit_code,
        "cancelled": cancelled,
        "success": success,
        "downloaded_paths": downloaded_paths,
        "primary_downloaded_path": primary_downloaded_path,
        "downloaded_path": primary_downloaded_path,
        "output": output.getvalue(),
        **playlist_progress.snapshot(result_kind=final_result_kind),
    })


# Pricovery Build 1: metadata-only discovery. Do not retain signed stream URLs.
def _discover_parsed_url(value):
    if not isinstance(value, str) or not value:
        return "", None
    value = value.strip()
    try:
        parts = urllib.parse.urlsplit(value)
        if (parts.scheme in ("https", "http") and parts.hostname and
                "@" not in parts.netloc and "\\" not in parts.netloc and
                not any(ch.isspace() for ch in parts.netloc) and parts.port != 0):
            return value, parts
    except ValueError:
        pass
    return "", None


def _discover_http_url(value):
    return _discover_parsed_url(value)[0]


def _discover_recognize(page, links, extractors):
    """Match only observed media cards using local extractor classes. No requests."""
    import re
    _, source = _discover_parsed_url(page)
    if not source or source.scheme != "https" or source.port or not isinstance(links, list):
        return []
    classes = [ie for ie in extractors if ie.__name__ not in
               ("GenericIE", "UnsupportedIE", "CommonMistakesIE", "UnicodeBOMIE", "KnownDRMIE", "KnownPiracyIE")]
    found, seen = [], set()
    for index, value in enumerate(links[:24]):
        url, target = _discover_parsed_url(value)
        if (not target or target.scheme != "https" or target.port or target.hostname != source.hostname
                or len(url) > 1024 or url in seen or target.fragment or url == page
                or target.path in ("", "/") or re.search(
                    r"/(?:logout|signin|signout|login|register|account|buy|delete|remove|report|subscribe|"
                    r"unsubscribe|checkout|action|captcha|payment|download|auth|redirect|upload|profile|settings)(?:[./_-]|$)",
                    urllib.parse.unquote(target.path), re.I)
                or target.query and not re.fullmatch(r"(?:id|v|vid|video_?id|clip_id|reel_id|list|playlist_?id|playlist)=[\w.-]{1,140}", target.query, re.I)):
            continue
        seen.add(url)
        for pos, ie in enumerate(classes):
            try:
                if not ie.suitable(url):
                    continue
            except Exception:
                continue
            found.append(index)
            # Other cards usually share the same handler. Keep this hint
            # within the call so there is no cross-profile browsing record.
            if pos:
                classes.insert(0, classes.pop(pos))
            break
    return found


def pricovery_recognize(page, candidates):
    try:
        import_yt_dlp_with_plugins()
        from yt_dlp.extractor import gen_extractor_classes
        return json.dumps(_discover_recognize(page, json.loads(candidates), gen_extractor_classes()))
    except Exception:
        return "[]"


def _discover_youtube_id(parts):
    """Mirror PricoveryProfilePolicy.youtubeID for a single public post."""
    import re
    if not parts or parts.hostname not in ("m.youtube.com", "www.youtube.com", "youtube.com") or parts.port:
        return None
    if parts.path.rstrip("/") == "/watch":
        ids = urllib.parse.parse_qs(parts.query, keep_blank_values=True).get("v", [])
        if len(ids) == 1 and re.fullmatch(r"[A-Za-z0-9_-]{11}", ids[0]):
            return ids[0]
        return None
    match = re.fullmatch(r"/(?:shorts|embed)/([A-Za-z0-9_-]{11})/?", parts.path)
    return match[1] if match else None


def _discover_same_video(info, expected):
    # A playlist, redirect or recycled reel must never provide another
    # video's streams, even for the short-lived progressive cache.
    if info.get("entries") is not None or info.get("id") != expected:
        return False
    for key in ("webpage_url", "original_url", "url"):
        _, address = _discover_parsed_url(info.get(key))
        observed = _discover_youtube_id(address)
        if observed and observed != expected:
            return False
    return True


def _discover_page_url(info, fallback="", parents=()):
    import re
    for key in ("webpage_url", "original_url", "url"):
        _, parts = _discover_parsed_url(info.get(key))
        if parts and parts.path.startswith("/shorts/") and (short_id := _discover_youtube_id(parts)):
            if info.get("id") and not _discover_same_video(info, short_id):
                return ""
            post = "https://" + parts.hostname + "/shorts/" + short_id
            if post not in parents:
                return post
    # Metadata from a flat playlist may name its cover as the original.
    # Prefer the child page and retain genuine standalone photo entries.
    artwork = set()
    if parents:
        thumbnail = _discover_http_url(info.get("thumbnail"))
        if thumbnail:
            artwork.add(thumbnail.partition("#")[0])
        thumbnails = info.get("thumbnails")
        if isinstance(thumbnails, list):
            for candidate in thumbnails:
                if isinstance(candidate, dict):
                    thumbnail = _discover_http_url(candidate.get("url"))
                    if thumbnail:
                        artwork.add(thumbnail.partition("#")[0])
    excluded = set(parents) | artwork
    for key in ("webpage_url", "original_url"):
        url = _discover_http_url(info.get(key))
        if url and url.partition("#")[0] not in excluded and (
            not parents or not re.search(r"\.(?:png|jpg|webp|jpeg|gif|avif)(?:[?#]|$)", url, re.I)
        ):
            return url
    if str(info.get("ie_key") or "").lower() == "youtube" and info.get("id"):
        return "https://www.youtube.com/watch?v=" + urllib.parse.quote(str(info["id"]), safe="")
    url = _discover_http_url(info.get("url"))
    if url and url.partition("#")[0] not in excluded:
        return url
    return _discover_http_url(fallback)


def _discover_tags(entry):
    tags = []
    for field in ("tags", "categories"):
        values = entry.get(field)
        if isinstance(values, str):
            values = [values]
        if isinstance(values, (tuple, list)):
            for tag in values[:24]:
                if isinstance(tag, str) and tag.strip():
                    tags.append(tag.strip()[:60])
                    if len(tags) == 24:
                        return tags
    return tags


def _discover_dimension(value):
    # JSON booleans are not Swift Ints, even though bool is a Python int subtype.
    return value if type(value) is int and 0 < value <= 2147483647 else None


def _discover_artwork(entry):
    # Prefer a supplied tile-sized rendition to downloading full-resolution art.
    # Inspect metadata only. Never fetch a list of remote thumbnails to compare them.
    fallback = _discover_http_url(entry.get("thumbnail"))
    previews = entry.get("thumbnails")
    best, cost = "", float("inf")
    if isinstance(previews, (tuple, list)):
        for item in reversed(previews[-48:]):
            if not isinstance(item, dict):
                continue
            url, parts = _discover_parsed_url(item.get("url"))
            if not url or parts.path.lower().endswith((".mhtml",".vtt",".mp4",".m3u8")):
                continue
            fallback = fallback or url
            width = _discover_dimension(item.get("width"))
            height = _discover_dimension(item.get("height"))
            if not width or not height or min(width,height) < 144 or max(width,height) > 800:
                continue
            distance = abs(max(width,height)-480)
            if distance < cost:
                best, cost = url, distance
    return best or fallback or ""


def _discover_rows(info, fallback="", limit=30):
    entries = info.get("entries")
    single_item = entries is None
    if single_item:
        if not (info.get("formats") or info.get("url") or info.get("requested_formats")):
            return []
        entries = [info]
    # Flat playlist entries often repeat the listing address for every item.
    parents = set() if single_item else {
        _discover_http_url(value).partition("#")[0]
        for value in (fallback, info.get("webpage_url"), info.get("original_url"))
    }
    rows = []
    seen = set()
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        page = _discover_page_url(entry, fallback if single_item else "", parents)
        if not page or page in seen:
            continue
        seen.add(page)
        creator = next((name.strip()[:160] for name in (entry.get("uploader_id"), entry.get("creator"),
                        entry.get("uploader"), entry.get("channel")) if isinstance(name, str) and name.strip()), None)
        caption = entry.get("description")
        site_label = next((name.strip()[:160] for name in (entry.get("site_name"), entry.get("publisher"),
                          info.get("site_name"), info.get("publisher"))
                          if isinstance(name, str) and name.strip()), None)
        rows.append({"url": page, "title": str(entry.get("title") or page),
                     "thumbnail": _discover_artwork(entry),
                     "width": _discover_dimension(entry.get("width")),
                     "height": _discover_dimension(entry.get("height")),
                     "tags": _discover_tags(entry), "creator": creator, "siteLabel": site_label,
                     "live": entry.get("is_live") is True or entry.get("live_status") == "is_live",
                     "caption": caption.strip()[:3000] if isinstance(caption, str) else None})
        if len(rows) >= limit:
            break
    return rows


def _discover_variants(info, allow_video_only=False):
    if info.get("has_drm") or info.get("is_live") and not info.get("formats"):
        return []
    choices, seen, masters = [], set(), {}
    for item in reversed(info.get("formats") or [info]):
        if not isinstance(item, dict) or item.get("has_drm") or item.get("requested_formats"):
            continue
        video_only = item.get("acodec") == "none" and item.get("vcodec") not in (None, "", "none")
        if item.get("vcodec") == "none" or item.get("acodec") == "none":
            # AVPlayer can select separate tracks when the extractor reports
            # an identical HLS master for both. Never combine unrelated URLs.
            master, parsed = _discover_parsed_url(item.get("manifest_url"))
            if (parsed and parsed.scheme == "https" and not parsed.port
                    and (parsed.path.lower().endswith(".m3u8")
                         or parsed.hostname.endswith(".googlevideo.com") and "/api/manifest/hls_playlist/" in parsed.path)
                    and str(item.get("protocol") or "").startswith("m3u8")):
                for codec in ("vcodec", "acodec"):
                    if item.get(codec) and item[codec] != "none":
                        masters.setdefault(master, {})[codec] = item
            if not (allow_video_only and video_only):
                continue
        url, parts = _discover_parsed_url(item.get("url"))
        if not url or url in seen:
            continue
        if parts.hostname.endswith(".googlevideo.com") and (
            parts.scheme != "https" or parts.port or
            "range" in urllib.parse.parse_qs(parts.query, keep_blank_values=True)
        ):
            # A byte-range fetch from the player is not a full video.
            continue
        hls = str(item.get("protocol") or "").startswith("m3u8") or parts.path.endswith(".m3u8")
        codec = str(item.get("vcodec") or "").lower()
        if not hls and (item.get("ext") not in ("mp4", "mov", "m4v") or
                        (codec and not codec.startswith(("avc1", "avc3", "h264", "hvc1", "hev1", "hevc")))):
            continue
        if not hls and item.get("protocol") not in (None, "https", "http"):
            continue
        if video_only and (hls or parts.scheme != "https" or parts.port):
            continue
        seen.add(url)
        choices.append((url, hls, item))
    for master, tracks in masters.items():
        if master not in seen and len(tracks) == 2:
            choices.append((master, True, tracks["vcodec"]))

    def priority(choice):
        height = choice[2].get("height")
        return (not choice[1], abs((height or 720) - 720) if isinstance(height, (int, float)) else 0)

    choices.sort(key=priority)
    return choices


def _discover_streams(options, mode="auto"):
    # Offer at most two alternatives per transport. Keep the existing automatic order.
    def key(choice):
        dims = [v for v in (choice[2].get("width"), choice[2].get("height"))
                if type(v) in (float, int) and 0 < v <= 32768]
        if not dims:
            return (1, 0)
        short = min(dims)
        return (0, -short if mode == "higher" else abs(short - 480))

    chosen = []
    for hls in (True, False):
        group = [item for item in options if item[1] == hls]
        if mode in ("higher", "saver"):
            group.sort(key=key)
        chosen.extend(item[0] for item in group[:2])
    return chosen


def _discover_playable(info):
    choices = _discover_variants(info)
    return choices[0][0] if choices else ""


def _discover_cache(downloader, info, path, selected=None):
    # A single bounded progressive file, no manifests, external tools or saved library items.
    import time
    from yt_dlp.networking import Request
    if info.get("is_live") or not path:
        return False
    limit = 24 * 1024 * 1024
    for url, hls, item in _discover_variants(info):
        if hls or (item.get("filesize") or 0) > limit or not url.startswith("https://"):
            continue
        headers = {k: v for k, v in (item.get("http_headers") or info.get("http_headers") or {}).items()
                   if k.lower() in ("user-agent", "referer", "origin", "accept")}
        start = time.monotonic()
        with downloader.urlopen(Request(url, headers=headers)) as response:
            if int(response.headers.get("Content-Length") or 0) > limit:
                return False
            with open(path, "xb") as file:
                total = 0
                while time.monotonic() - start < 10:
                    chunk = response.read(65536)
                    if not chunk:
                        if total and selected is not None:
                            selected["stream"] = url
                        return total > 0
                    total += len(chunk)
                    if total > limit:
                        return False
                    file.write(chunk)
        return False
    return False


def _discover_source(value, resolve=False):
    url, parts = _discover_parsed_url(value)
    if (parts and parts.hostname in ("youtube.com", "www.youtube.com", "m.youtube.com")
            and parts.path.startswith("/shorts/") and parts.path.strip("/") != "shorts"):
        # Keep the host for cookie scoping. Discard reel position, list and
        # tracking parameters that can turn one video into a playlist request.
        short_id = _discover_youtube_id(parts)
        if not short_id:
            return ""
        return "https://" + parts.hostname + "/shorts/" + short_id
    return url


def _discover_window(offset):
    start = max(0, int(offset)) + 1
    return start, start + 29


def pricovery_discover(value, resolve=False, cookie_file_path="", cache_path="", page_offset=0):
    """Enumerate public source links or resolve a single direct playback URL."""
    try:
        target = _discover_source(value, resolve)
        if not target:
            return json.dumps({"error": "Enter a valid website URL."})
        parsed = urllib.parse.urlsplit(target)
        if parsed.hostname in ("youtube.com", "www.youtube.com", "m.youtube.com") and parsed.path.strip("/") == "shorts":
            return json.dumps({"items": [], "more": False, "error": "Open the Shorts listing to find individual posts."})
        expected = _discover_youtube_id(parsed) if resolve or parsed.path.startswith("/shorts/") else None
        start, end = _discover_window(page_offset)
        yt_dlp = import_yt_dlp_with_plugins()
        options = {
            **runtime_default_options(),
            "quiet": True, "no_warnings": True, "skip_download": True,
            "socket_timeout": 12, "retries": 1, "extractor_retries": 1,
            "playliststart": start, "playlistend": end, "noplaylist": bool(resolve or expected),
            "extract_flat": False if resolve else "in_playlist",
            "format": "best[ext=mp4]/best/bestvideo+bestaudio", "ignore_no_formats_error": True,
        }
        if cookie_file_path and os.path.isfile(cookie_file_path):
            options["cookiefile"] = cookie_file_path
        output = TailBuffer()
        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            with embedded_quickjs(), yt_dlp.YoutubeDL(options) as downloader:
                info = downloader.extract_info(target, download=False) or {}
                if expected and not _discover_same_video(info, expected):
                    return json.dumps({"error": "Could not verify the selected YouTube video."})
                if cache_path and resolve:
                    result = {}
                    result["cached"] = _discover_cache(downloader, info, cache_path, result)
                    return json.dumps(result)
        if resolve:
            options = _discover_variants(info)
            chosen = _discover_streams(options)
            if not chosen and expected and (
                info.get("has_drm") or
                info.get("availability") in ("private", "needs_auth", "subscriber_only", "premium_only") or
                any(isinstance(item, dict) and item.get("has_drm") for item in info.get("formats") or [])
            ):
                return json.dumps({"error": "Playback is restricted."})
            silent = []
            if not chosen and expected:
                # Keep these separate so the other exact route can try audio-capable formats first.
                silent = _discover_streams(_discover_variants(info, allow_video_only=True))
            return json.dumps({"streams": chosen, "stream": chosen[0] if chosen else None,
                               "videoOnlyStreams": silent, "formatCount": len(info.get("formats") or []),
                               "saverStreams": _discover_streams(options,"saver"),
                               "higherStreams": _discover_streams(options,"higher"),
                               "error": None if chosen else "No compatible stream."})
        rows = _discover_rows(info, target) if not page_offset or info.get("entries") is not None else []
        return json.dumps({"items": rows, "more": len(info.get("entries") or []) >= 30, "error": None if rows else "No media returned. Browse this source or try a playlist."})
    except Exception:
        # Do not expose source tokens/headers in public diagnostics.
        return json.dumps({"error": "This source could not be resolved. Browse the page or try another link."})

