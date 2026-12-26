# Build 1 acceptance and limits

- Start at the native Discover tab; keep original download, saved media, console and settings.
- Submit a page or playlist URL; enumerate no more than 30 yt-dlp candidates, with browser fallback. Browser uses ephemeral WebKit storage and only scans normal DOM links/media; no credential interception, private endpoint probing, or CAPTCHA bypass.
- Swipe vertically; stop and cancel stale work, keep at most current and next AVPlayer, prefer a five-second AVFoundation forward buffer plus paused preroll. Buffer length is a target, not a measured guarantee.
- Store local bounded route scores per host for yt-dlp vs gallery-dl vs browser. This is a deterministic adaptive heuristic, not machine-learning reinforcement training. No learning telemetry.
- Measure cold discovery, first-frame, next-frame after swipe, memory and range buffering on iPhone. No claim until device test. Separate A/V, custom headers, DRM, and sites requiring access credentials are deferred.
- Reference: user's Local Tape IPA; original source deleted. Interface rebuilt, not recovered.

Mixed media revision: use existing gallery-dl on metadata failure, scan visible images in browser, render GIF/WebP using isolated script-disabled WebKit, bounded 12 MiB preview memory per item and next-item image prefetch. No geolocation or region selection.

Prefer vertical is enabled by default and persisted. Sort known portrait items first, unknown orientation second, known landscape last; preserve source order inside each group. Use measured dimensions when present, with short/reel URL hints only for missing metadata. The preference does not remove landscape content or alter region settings.
