# Build 1 acceptance and limits

- Start at the native Discover tab; keep original download, saved media, console and settings.
- Submit a page or playlist URL; enumerate no more than 30 yt-dlp candidates, with browser fallback. Browser uses an independent persistent WebKit data store per profile and only scans normal DOM links/media; no credential interception, private endpoint probing, or CAPTCHA bypass.
- Swipe vertically; stop and cancel stale work, keep at most current and next AVPlayer, prefer a five-second AVFoundation forward buffer plus paused preroll. Buffer length is a target, not a measured guarantee.
- Store local bounded route scores per host for yt-dlp vs gallery-dl vs browser. This is a deterministic adaptive heuristic, not machine-learning reinforcement training. No learning telemetry.
- Measure cold discovery, first-frame, next-frame after swipe, memory and range buffering on iPhone. No claim until device test. Separate A/V, custom playback headers and DRM are deferred. Login-dependent extractor support varies by site.
- Reference: user's Local Tape IPA; original source deleted. Interface rebuilt, not recovered.

Mixed media revision: use existing gallery-dl on metadata failure, scan visible images in browser, render GIF/WebP using isolated script-disabled WebKit, bounded 12 MiB preview memory per item and next-item image prefetch. No geolocation or region selection.

Prefer vertical is enabled by default and persisted. Sort known portrait items first, unknown orientation second, known landscape last; preserve source order inside each group. Use measured dimensions when present, with short/reel URL hints only for missing metadata. The preference does not remove landscape content or alter region settings.

Profile/session revision: named profiles persist independently; source URLs and opt-in flags persist using local preferences. Native WebKit stores all browser session state separately per profile. Extraction uses only domain-scoped, protected temporary cookie files when explicitly enabled for a source; data is removed after the operation. Passwords are never stored by Pricovery. Source results mix incrementally, avoiding a cold all-source barrier and preserving current scroll position. Explicit native Liquid Glass compatible with iOS 26+; native tab and sheet controls. Signed-in recommendations depend on each site's support and sessions can expire. OSLog records media preparation timing without the URL. Device timings and Swift XCTest execution are not yet verified.

Local interest map: per-profile explicit tags and bounded learned tag weights from source metadata, page keywords and title words. More/Less feedback changes scores by ±3 (bounded ±20); explicit tag matches add 10. Portrait preference is the primary ranking signal when enabled, and interest scores rank items inside the aspect tier. No automatic external Likes or account mutation. Watch-time learning is deferred until reliable playback instrumentation is available.
