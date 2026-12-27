# Pricovery · Private Discovery

This is the product contract, implementation map and acceptance ledger for Discover. Pricovery is a private, local-first media feed based on Palladium. Preserve upstream GPL notices and download, library, settings and console workflows. The primary job is to open one personal queue of media from chosen websites and swipe between items without learning each site's interface.

## Ownership and journey

1. Launch blank with no source requests until the user chooses a profile for this session or sets an explicit startup default. The profile UUID owns sources, preferences, learned weights and its WebKit store. Selecting a different profile does not change the default. Keep old profiles and sessions on upgrade. Build 5 saved a seed indistinguishable from an intentional URL, so never silently erase it or auto-select it.
2. Add an HTTP(S) link or choose a suggested short section. Public discovery works where the site permits it. Only explicit browsing opens a website. Persistent sign-in is optional. Only authorized sources may use the profile session for extraction. Respect access controls, expiry and regional restrictions.
3. Discover in the background using page signals, portrait measurements, yt-dlp and gallery results. A directory is a source. The extractor catalogue is not a list of working feeds. Deduplicate and mix sources, prefer vertical by default, keep landscape media centered, rank by local tags and feedback. Keep the current position stable. Never turn a failed search into a website card. Report empty or unavailable sources and allow manual retry.
4. The feed model owns candidate validation, current selection, one active native player, bounded lookahead and pagination. Admit decoded images including GIF/WebP or playable video. One vertical swipe advances one item in Discover. Autoplay on arrival, tap to pause/resume, hold either edge for 2× and release to restore. Landscape uses fullscreen controls. Stop other playback on navigation or interruption.
5. Aim for five seconds of contiguous media for each of the next six items, or the remainder of shorter clips. Measure buffered ranges separately from readiness. After 2.5 seconds of advancing playback request 30 seconds ahead without restarting or saving a download. Pause and stall time earn no credit. Replenish as sources permit, stop on exhaustion, bound work and memory. No backend required.
6. Keep local preferences independent of remote likes. Longer-term work includes site-specific opt-in reactions, richer interest-driven retrieval and optional local article summarization. These require separate capability checks and acceptance. No implicit posting or location sharing.
7. Console exports one local JSON session with numeric events. Never include URLs, credentials, titles, raw logs or profile names. Sharing remains manual.

## Build 6 integration gate

Baseline e7e2e71 had a hardcoded source and two page fallbacks. Seven added checks failed or errored on the baseline. Use the commit containing this document for the exact change set and workflow artifact. Revert that commit to roll back code, preserving profile storage. Earlier versions may resume automatic discovery.

Each row has equal weight. Require at least 90% and every critical row. Unknown or blocked cases earn no credit. No public release on compilation alone.

| Journey | Evidence required | Critical |
|---|---|---|
| Clean start, upgrade, default set/clear and relaunch | Zero implicit source loads and unchanged old records | Yes |
| Two profiles, same host, session off/on, cancel during fetch | No cross-profile items or credentials | Yes |
| Empty page, failed stream, offline and mixed valid links | No website cards, recover without leaving Discover | Yes |
| MP4, HLS, GIF, WebP, still image | Actual presentation and playback, no overlapping audio | Yes |
| Rapid swipe, reverse, tap, edge hold, rotate, tab and resume | Correct visible item, rate and controls | Yes |
| Six upcoming items, short clip, stalls and promotion | Export ranges, warm starts and promotion timings | Yes |
| Exhaustion, repeated pages, large playlists | No endless loop, duplicate cards or unbounded retained media | Yes |
| Console export and clear | Synthetic privacy test and device file inspection | Yes |
| Download, Library, Settings, Console and accessibility | VoiceOver, motion, contrast and controls on device | Yes |
| Cold/warm latency, slow connections and memory pressure | Compare same fixtures on device, include median and p95 | No |

Run scripts/python_tests via unittest discovery, node scripts/test_portrait_scan.cjs, python3 scripts/test_short_routes.py and python3 scripts/test_diagnostics.py. Attach device results to the tested revision. Until verified these device gates remain open.

### Candidate evidence

The combined local subset passed 17 Python tests and the synthetic JavaScript scanner suite. The added seven checks comprise five structural boundaries and two Python behavior tests. They do not prove iOS playback. The workflow also runs the Swift buffer policy, redacted export and IPA verification. See Actions for actual execution status. Device gates are pending. No device speedup measured.

The rolling queue validates up to six ahead, retains recent history and paginates yt-dlp lists in batches of 30. A finite gallery or scanned page may end. A new search or refresh can retry unavailable items. Only the active player advances. After 2.5 seconds, local tags receive one point per item per feed run. Explicit feedback weighs three points. Buffer slot milliseconds of -1 identify a prepared image. A ready count alone cannot establish sustained playback.

### Simulator prerequisite

Before packaging, the workflow compiles the Discover source into a disposable iOS Simulator host. It checks startup/defaults, local MP4 rejection and playback, pause/resume, rate changes, promotion, six measured buffer slots, forward/reverse selection, decoded images and stale work after a profile change. Fixtures are a generated 12-second silent H.264 test pattern, solid images and invalid HTML. Only loopback requests are expected. Extraction, cookie serialization and telemetry collection have test doubles. A pass cannot certify real website access, physical gestures, authenticated extraction, accessibility or full-app recovery. Results belong to the exact workflow revision.

The extended simulator check also uses the same silent video as an HLS test stream, an in-memory HTML listing rendered by WebKit, two independent WebKit cookie stores, and profile feedback/reset. These local fixtures do not use any external accounts.

## Build 7 · site privacy

WebKit loads a local third-party ad network list before browsing or scanning. Reject only explicit optional-cookie choices in recognized consent panels. Leave ambiguous choices, forms, payments and verification to the person using the site. Site-specific promotion selectors supplement common heuristics for YouTube, TikTok, Reddit, Instagram and Facebook. These rules cannot classify every ad or cover third-party frames. They do not filter yt-dlp or native player requests.

In the website browser, open the shield to hide an element, remember a media location, reset selections, disable filtering or explicitly enable the profile session and retry. The picker stores structural paths per profile UUID and exact standard HTTPS host. It never saves text, input values or scripts. Layout changes can invalidate a path or match a different element. Reset and reselect if the site changes. Session reuse is a separate choice. No automatic verification or fabricated answers.

### Shared discovery fallback

The scanner recognizes structured VideoObject and ImageObject records, nested media sources and lazy-loaded URLs independently of the platform list. Public scans allow common www, m and mobile aliases with an otherwise identical domain. Signed-in navigation, rule keys and cookie export stay scoped to the authorized host. When extraction yields no stream, scan the individual same-site page once for direct media. Never display that page in Discover. The native player must still validate each result. A site may expose no compatible media.

The added JavaScript fixtures reproduced the missing structured data on three synthetic hosts before the change and passed after it. Live-site coverage and the iOS workflow need separate verification.

## Build 8 · URL discovery and browser lessons

Paste a URL in Discover. Direct videos and photos use native validation. Listings also check WebKit for video links, ordinary article images, gallery originals, structured media, and HLS resources used by the loaded video. The WebKit bridge now awaits explicit typed completion handlers. The previous implicit calls discarded the scan and picker results. Rejected URLs can be tried again. Initial playback keeps the validation queue running.

If discovery fails, tap Teach Discover, navigate to the media, and use the shield. Teach media location saves a structural selector for this profile on this exact HTTPS host. A selector may match a group of similar siblings. Check the match count and tap Add media. Use Save this page as a source to explicitly remember a new path without a query or fragment. Session access is separate. Teaching never records a series of taps, form contents or credentials. DOM changes, verification, DRM, unsupported formats and some embedded players can still require the website.

Hide an ad or element is reversible. Undo last hide, forget a media location, reset selections, or disable this site's filters. The browser and scanner share WebKit protection. Build-time snapshots use the base Steven Black unified hosts file and the supported domain rules from EasyList. The processor excludes URL patterns, cosmetics, unsupported options and host exceptions. The data and attribution ship in PricoveryFilters. The app caches compiled rules by content hash. Protection blocks matching third-party WebKit requests. It does not configure system DNS or filter AVPlayer or Python traffic. Rebuild to refresh the snapshots.

The simulator runs the production WebKit bridge, in-memory listings, saved lessons, element hiding and a small offline sample compiled with the packaging converter. Live source availability, full list compilation cost, and device gestures still need separate testing.

### Build 8 follow-up · Feed and ranking

The For You feed uses a single vertical pager, fills near-matching portrait video, centers wide video, and includes a progress indicator. A tap pauses, a double tap adds a local heart, and holding either edge temporarily doubles the rate. A heart or minus can be undone during the current feed. Explicit reactions rerank the queue ahead, leaving the current item and history in place.

Only advancing playback contributes time. A forward swipe after 0.35 to 1.4 seconds of play can subtract one point. Watching 2.5 seconds adds one point, and reaching 80% of the duration (bounded between 6 and 30 seconds) can add another. Each implicit signal is limited to once per item per feed session. Explicit feedback carries three points. Tag weights remain capped per profile. No remote like, implicit search or raw watch history is uploaded. Cached tag features and orientation are scoped to one profile and invalidated by metadata and preference changes.

Up to three upcoming images can load concurrently, down to one in Low Power Mode. Only the visible GIF or WebP uses its animation view. The simulator verifies image admission order, and the ranking benchmark compares identical 180-item windows and changing preferences against the previous ranking implementation. Timing describes only that workload.

### Build 9 · Controls and continuous discovery

- Hold or drag the portrait timeline. It grows, shows the destination time and displays a small frame when the asset permits image generation. Release to seek. A paused player stays paused. Indefinite live streams have no finite timeline. Preview frames stay in a bounded memory cache.
- Long-press a feed action for help. The speaker controls native player audio. The top filter opens source order and vertical preference. The bottom list shows upcoming media, where each item came from, and profile exclusions. The profile menu also opens this list after the final item is excluded. Settings → Discover contains playback, learning, scrolling, help and filter defaults.
- Download receives the selected remote stream, including the selected cache variant. Expiring URLs and requests that require special headers can still fail in the download engine. URLs and frames stay out of exported feed diagnostics.
- The shield picker highlights a target before saving. Adjust the hide area with Child / Parent and confirm with the checkmark. The app rechecks the origin and live element before saving. Cancel leaves the site rules unchanged. Use Undo last hide if a site changes its layout.
- Up to three active listing views can supply more items from nested scrollers or lazy pages. Reused nodes need a distinct HTTP(S) resource or a distinct permalink per video. The scanner skips marked ads, stops at verification prompts and limits repeated unsuccessful attempts. A site with an opaque player and no usable media address may still need manual browsing.
- Regression checks include recycled nodes, per-profile exclusions, an ad followed by delayed rows, playback seek and mute, stable media handoff and target confirmation. Physical gestures, actual audio tracks and individual live websites require device tests.


### Full video links and full screen

For hover galleries, open the shield and choose Video thumbnails. Auto uses the card's media link and preview signals. Full links follows the same-site video destination and suppresses the thumbnail resource. Inline opts into the embedded media. The Teach media location panel also saves this choice with the checkmark. The setting is specific to the site and profile. Duration alone never identifies an ad or preview. The app does not simulate clicks. If a button has no usable link, open the item manually and teach the full player.

The expand button below Save hides feed controls. Tap the media to restore them. Settings → Discover → Keep timeline in full screen controls whether the timeline remains visible. Reduce Motion uses a short fade. The native landscape player remains available when viewing the feed normally.


### Topic hygiene

The learning and ranking paths strip web addresses before splitting a title into words. They filter the source's host labels, common file types and navigation words from inferred topics and visible hashtag metadata. A profile can still have an explicit NASA interest, and a real mention of NASA in another source can rank. Existing automatic weights are cleaned once. The migration only removes a source name when other address fragments support that interpretation. Manual interests stay separate.


### Library and replay

Tap Save in Discover. Bookmark in Library saves a link for online replay in the selected profile. It also selects Bookmarks for the next Library visit. Download media sends the current stream to the existing download options. Neither operation performs the other.

Library separates Bookmarks and Downloads. Switch profiles in Bookmarks, tap an entry to replay in the app, or swipe to remove a bookmark. A bookmark does not contain a media file. The app prefers a stable item permalink when available. Direct signed links can expire. Bookmark files use iOS complete file protection in Application Support and are excluded from backups. Replay uses a separate player, checks the current source's session permission again, and does not add watch-time points or replace the Discover queue.

For the local build, run `bash Xcode26/build.sh` from the exact committed revision on a Mac with full Xcode 26.6. Test saving, relaunching, replay, profile isolation, removing bookmarks and opening old downloads. Run the iOS Simulator probe separately with `python3 scripts/feed_test/run.py` on a Mac with an installed simulator.

