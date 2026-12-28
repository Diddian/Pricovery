# Pricovery · Private Discovery

See the [roadmap for Builds 11–14](ROADMAP.md) for planned changes, acceptance tests and the build recovery procedure.

This is the product contract, implementation map and acceptance ledger for Tapes and Explore. Pricovery is a private, local-first media feed based on Palladium. Preserve upstream GPL notices and download, library, settings and console workflows. The primary job is to open one personal queue of media from chosen websites and swipe between items without learning each site's interface.

## Ownership and journey

1. Launch blank on first use. Later launches use the default profile or resume the last active profile. The profile UUID owns sources, preferences, learned weights and its WebKit store. Selecting a different profile does not change the default. Keep old profiles and sessions on upgrade. Build 5 saved a seed indistinguishable from an intentional URL, so preserve user sources and allow individual sites to be paused.
2. Add an HTTP(S) link or choose a suggested short section. Public discovery works where the site permits it. Only explicit browsing opens a website. Persistent sign-in is optional. Only authorized sources may use the profile session for extraction. Respect access controls, expiry and regional restrictions.
3. Discover in the background using page signals, portrait measurements, yt-dlp and gallery results. A directory is a source. The extractor catalogue is not a list of working feeds. Deduplicate and mix sources, include all orientations, keep landscape media centered, rank by local tags and feedback. Keep the current position stable. Never turn a failed search into a website card. Report empty or unavailable sources and allow manual retry.
4. The feed model owns candidate validation, current selection, one active native player, bounded lookahead and pagination. Admit decoded images including GIF/WebP or playable video. One vertical swipe advances one item in Tapes. Autoplay on arrival, tap to pause/resume, hold either edge for 2× and release to restore. Landscape uses fullscreen controls. Stop other playback on navigation or interruption.
5. Aim for five seconds of contiguous media for each of the next six items, or the remainder of shorter clips. Measure buffered ranges separately from readiness. After 2.5 seconds of advancing playback request 30 seconds ahead without restarting or saving a download. Pause and stall time earn no credit. Replenish as sources permit, stop on exhaustion, bound work and memory. No backend required.
6. Keep local preferences independent of remote likes. Longer-term work includes site-specific opt-in reactions, richer interest-driven retrieval and optional local article summarization. These require separate capability checks and acceptance. No implicit posting or location sharing.
7. Console exports one local JSON session with numeric events. Never include URLs, credentials, titles, raw logs or profile names. Sharing remains manual.

## Build 10 · Hide Distracting Items

In the browser, tap the **crossed-out eye** beside Back or choose **Hide Distracting Items** in the shield menu. Tap the cover you see. Slide toward **Parent** if the outline encloses only an icon. Tap **Hide**. The cover disappears, the picker stays open and the next element at that point is selected. Repeat until you see the media. **Undo** puts the most recent layer back. **Done** keeps temporary changes on this document. **Show Hidden Items** in the shield menu restores them together without reloading.

- **Use media** takes the selected element into teaching. Check the match count and confirm with the checkmark. **Add media** sends matches to Tapes.
- **Media list** shows resources the browser has already seen. Use it when the player has no reusable location or is painted on a canvas.
- **Always hide an element** in the shield saves a rule for this site and profile. The quick picker has its own temporary undo stack and never creates a permanent rule.

The quick picker keeps references inside the current page. It can hide a whole iframe and ordinary overlays regardless of their size, depth, media type or pointer behavior. The browser controls access inside other origins and closed components. A local display change does not sign in, submit anything, satisfy a site check or decrypt media.

The regression case failed on f8495ec. Run `node scripts/test_portrait_scan.cjs` to check two opaque layers, selection of the revealed video, undo, stale references and a 44-level layout. The simulator fixture in `scripts/feed_test/Probe.swift` exercises the same JavaScript in WebKit. Confirm the toolbar, rotation and gesture behavior on the phone as well.


## Build 10 follow-up · Reel discovery and Media inspector

This development patch keeps the Build 10 number. Compare the source revision with [31a9de5](https://github.com/Diddian/Pricovery/commit/31a9de59d2d1b08234bf7272cbe8532dad627f45) before installing. The historical line numbers and results in the verification section below refer to that revision.

### Using the repair

1. Paste a listing such as `www.sample.test/video?Id=`, an individual post such as `www.sample.test/video?id=42`, or `m.youtube.com/shorts`. The two sample.test addresses illustrate the syntax. They are offline fixtures. An empty identifier can lead to more posts when the page supplies links or changes its visible content. The scanner never invents or increments an identifier.
2. On a grid, Pricovery looks for a link on the thumbnail, a link beside it, a video attribute or a repeated tile pattern. It tries to play the full post. If the automatic choice is wrong, open **Browse and teach → shield → Media inspector**. Use **Open link** on the thumbnail row to visit its destination in the same browser. Back returns to the grid.
3. For an eligible direct player, video link, metadata or network request, select **Use as video source → Save method and add video**. The app queues that exact resource for validation. The site layout learns the kind of signal, format and a fingerprint of the media host. It checks freshly loaded resources on later visits. The shared rule holds no signed URL, account or cookie. Different folders on one CDN may still match the same rule. A new CDN hostname may require teaching again. **Forget media location** clears the rule on the affected layout.
4. Opening a same-host post from an inspector thumbnail preserves its grid as the feed entry when teaching the post. The detail method runs before generic extraction on subsequent matching posts. A redirect to a different address clears this parent association. The browser does not grant extraction permission to a new host.
5. For covers, try **Outline media** or **Outline ad layer**. Cycle through Layer, adjust Child / Parent and confirm with the checkmark. The picker can recover pointer-transparent media and select ordinary full-height overlays, including containers with video. Temporary hide lasts until reload. Permanent hides stay profile-specific. If the page recycled the item, rescan. Login and verification still require the website. Protected players, cross-origin frame contents and opaque browser object URLs cannot serve as direct media locations.

### What changed and how to verify it

The exact-URL checks added to Build 10 could discard an initial scan or a refill after a history change. The scanner now tracks the committed document and HTTPS origin. It still requires an exact address for detail resolution and inspector actions. Earlier versions also rejected query post links ending in a directory name, and a successful single-item extraction could leave a source without a continuation cursor. The feed now scans those sources for adjacent posts. A player and its current post share an identity. A failed extractor candidate gets a bounded detail-page attempt. Only native validation admits an item for playback.

Run `node scripts/test_reel_recovery.cjs` from the repository root. To compare older revisions, run this same script by absolute path with the older checkout as the working directory. It reads the actual embedded JavaScript. The test corpus includes new capabilities, so its score does not measure historical playback success. No site or account was contacted by these fixtures.

| Evidence | Result |
|---|---|
| New synthetic cases | Build 9 at 358688a passed 6/34. Build 10 at 31a9de5 passed 8/34. This patch passed 34/34. |
| Inherited checks | 19 scanner groups passed. All 69 Python tests passed, including 32 source wiring checks. The 32 checks alone cannot prove the user journeys. |
| Other checks | JavaScriptCore GTK parsed seven scripts. Picker and empty-rule smoke checks passed. Swift delimiter checks and the disposable Xcode project preparation passed. |
| Native testing | Open. The Linux environment lacks Swift, xcrun and Xcode. The iPhone simulator probe now includes query links, mobile canonical markup, an in-page history change, inspector actions and a rotated stream. Run the native checks below on the Mac. |

Paired synthetic scans against 31a9de5 used three rounds of 51 measured iterations per workload, alternating order with identical output signatures. Each cell gives the median of round medians and the median of round p95s in milliseconds. Use `node scripts/bench_scan.cjs 31a9de59d2d1b08234bf7272cbe8532dad627f45` in a checkout with that reference.

| Cards | Mixed before | Mixed after | Photos before | Photos after |
|---|---|---|---|---|
| 60 | 0.455 / 1.855 | 0.435 / 2.140 | 0.225 / 1.003 | 0.237 / 1.619 |
| 240 | 2.172 / 4.734 | 1.434 / 4.199 | 0.430 / 1.583 | 0.445 / 1.860 |
| 600 | 3.456 / 9.820 | 3.361 / 9.017 | 0.984 / 3.530 | 0.938 / 3.662 |

Results vary by workload. Small photo batches and some tail latencies got slower. These timings exclude page loads, WebKit layout, extraction and playback. No end-to-end speed claim follows.

**Release check remains open.** On an iPhone, test a real query feed past the first group, a linked grid through the second full video, and mobile Shorts past a URL change. Repeat with a slow network and a signed-in profile. Confirm no duplicate slot, stale selection or profile leak. Test a cover over a video, a full-screen ad and a protected prompt. Verify the selected stream starts, then relaunch and test the next post with a different media URL. Run the 32 native journeys below before release.


## Build 10 · Inspecting a covered player

Open a site using **Tapes → Sources → Browse and teach**. On a standard HTTPS page, open the shield.

1. Select **Media inspector** for a one-time report. **Inspect behind popups** starts off. Turn it on to inspect immediately and open the report when a prompt interrupts **Add media**. Switch it off to return to the page. The setting is local to this profile and exact host.
2. Check the evidence. A poster is the still frame. A player’s current source is the resource it selected. A media request means the browser already requested that path. An ad, a preload or a short preview can generate the same kind of request as a full video. A site can fetch those bytes while an overlay covers the player.
3. Use **Outline media** or **Outline ad layer** on a visible or covered element. Adjust the parent or layer and review the match count. The checkmark confirms a change. A request without an element cannot be highlighted. If the page recycled a card, rescan before selecting it again.
4. Use **Rescan this page** after a manual site interaction to compare the detected sources. A change means a new media path or structural signal. Query-only changes are ignored. The inspector reads the current document and existing resource timings. A rescan performs no fetch, click or form submission. An explicit link or video action can make a network request. An actual login, age check, CAPTCHA or paid access step still needs the site’s own process. Protected media, other frames and opaque player objects can limit the evidence available.
5. In **Tapes → More → Queue and media locations**, check the source, loading state and playback route for the same item. **Source diagnostics** lists scan counts, failures and retries. **Settings → Console** exports one local JSON with relative timings, numbered sources and counts. Evidence details, URL paths, raw logs, titles and cookie values stay out of that file.

### Feed and privacy

- The tabs are Tapes, Explore, Download, Library and Settings. Pull down at the top to refresh. The globe opens Add inside Sources. Reorder, pause or remove a site there. Profile selection and positive interests stay in the profile menu. Console moved to Settings.
- Tapes, two-column Explore, local tag search and the queue share one catalog. Explore shows only previews with narrow gutters. The magnifying glass opens search on demand. VoiceOver retains titles, formats and sources. When a poster is missing, Explore can request a still from an available video stream. Frame extraction is limited to two at a time or one in Low Power Mode. Selecting a queued item gives it priority. The queue includes pending candidates. Only validated streams and decoded images count as playable. More contains download, sound, fit, description, website, teaching, diagnostics and Suggest less. Bookmark is a separate one-tap action.
- A clean install has no seeded source. An explicit default wins over the last selected profile. A legacy installation without either can resume a single populated profile. Switching profiles clears the active feed and local search. Cookies, hidden elements, interest weights, exclusions, history, likes, playlists and bookmarks stay profile specific. The existing downloaded files remain separate. Only structural playback selectors and preview mode are shared across matching HTTPS hosts and layout patterns on this device.
- Initial discovery starts up to three sources concurrently. The feed serializes Python extraction, retains up to six browser cursors and bounds continuation. The mixer weighs site and topic feedback and reserves every fourth selection in its ranking pass for a less-served source. Loading delays can still change admission order. Live filtering relies on the available page signals.
- A slow unselected candidate may yield once to a later item. Scrub previews use a bounded image cache. A brief dwell requests a seek on the paused item when the destination is outside its buffer. Gray shows reported loaded ranges. Timing, seek precision, sound and the number of warm items depend on the stream, device and network.
- History keeps up to 1,500 recent items. Viewed posts are hidden for seven days by default, with Show seen available. A profile can clear history in Settings. No past likes or views are inferred during upgrade. A saved link can expire. An eligible saved video with a known post link gets one fallback attempt.

## Build 10 verification

**Development candidate. Native acceptance remains open.** The reference is [d744993](https://github.com/Diddian/Pricovery/commit/d744993f5966f5c147ec60836b7ab15ba7df7a0c) on `discover`. Build 9 is the migration baseline. The objective is a single feed from user-chosen media URLs. A fetched item should become available while a different site is still resolving. A page is only opened by an explicit browser action. Websites can require interaction or expose no usable media. Extractor coverage alone cannot establish that a site supplies a feed.

### Correct a result

1. From Tapes open **More → Correct this media**. The first section identifies the detection route. **This is an ad** excludes this post for the current profile. Undo it under **Queue and media locations**. To hide a directory, choose **Exclude this path** from the item's Queue menu. Check the exact host and path before confirming. Only the host and a fingerprint of that path are saved. **Teach an ad layer** opens the site so the user can choose the layer and confirm a reversible website rule.
2. **This is a thumbnail** follows an eligible item link in place. If there is no suitable link, select **Pick full link** on the website. Use **Teach full links** for the repeating layout. Preview the match count, confirm the highlighted target, then use **Add media**. Session permission remains separate. Ambiguous matches must never substitute an unrelated post under the user's finger.
3. **This is a photo** keeps the available still. A real short clip can remain a video. A short duration by itself does not identify a preview or an ad. **Source diagnostics** separates denied images, wrong type, size and decode errors.

### Evidence and acceptance

All 32 IDs in the approved proposal have a matching check in `scripts/python_tests/test_build10_connections.py`. Those checks read the actual source and cover connections between components. They do not execute Swift. The latest design takes precedence for N3. The grid shows previews only, with no visible titles, subtitles, source labels or format badges on tiles.

- The original suites passed 26 Python tests and 13 JavaScript groups. Running the expanded Python suite on an isolated copy of the reference produced 26 failures and 3 errors out of 69. This includes changed code contracts, so these are not 29 separate user-visible bugs. The candidate passed **69/69** including 48 source checks and 21 Python behavior tests. The embedded scanner and privacy scripts passed **19/19** fixture groups. The Linux ICU check passed 11 address examples. Shell syntax, Swift delimiter checks and the disposable Xcode project conversion passed. Swift compilation remains unverified.
- Malformed optional thumbnail data formerly terminated a complete batch. Dimensions now reject booleans and out-of-range values before Swift decoding. Three playlist entries that shared a parent URL previously collapsed into the parent. Now the three individual links survive. The full extraction entry point with a synthetic downloader returned 600 distinct posts across 24 pages from six fixture hosts. Every host retained 100 posts and 10 live flags. This verifies extraction and pagination data, not the native mixer.
- A single reused video element previously triggered seven URL parses, four ad checks and two image queries. The same fixture now needs two, one and one. Changing the resource in that element returns the new item. A full-size image link skips the previous 350 + 550 ms scheduled rechecks when no ambiguous visual remains. This is a timer budget, not measured display latency. Pending posters still get a second pass. A full-video attribute now survives Full links mode while a known hover teaser stays out.
- The active Swift state owner is `PricoveryFeedModel`. The pager, Explore and Queue read the same catalog. The scan owns its DOM cache for one synchronous read. The profile owns activity, sessions, feed state, likes and history. Only a constrained host/layout rule is reusable across profiles. Per-site task identity prevents stale completion from retiring another site's task. Queue validation, continuation and the single Python interpreter have separate lifetimes. One extra direct item can compete after 220 ms when capacity allows. Low Power Mode turns this off. Playback and explicit selection take priority.
- The bounded review covered the touched Swift view/model, Python discovery helper, simulator harness, tests, benchmarks and this ledger. The manual trace found a global refill bottleneck, a lock held through WebKit fallback, missing playlist identity, repeated metadata work and destructive resets during single-site teaching. The patch addresses these paths. Remaining risks include the large view/model file, main-thread storage and readback, concurrent cancellation, real website behavior, artwork isolation and device memory. No native trace, visual review or automated architecture report was available here.

Each lane has four mandatory cases worth 25 points each. A blocked case earns zero. The acceptance minimum is 90 with no mandatory case outstanding. These scores describe evidence coverage, not implementation progress.

| Lane | Case 1 | Case 2 | Case 3 | Case 4 | Result |
|---|---|---|---|---|---|
| Discovery | Pass · ordered scans, ads and recycled slots | Pass · photo decision, full links, popups and JS gallery exclusions | Pass · extraction, metadata and stream safety | Blocked · six real WebKit sources and sessions | 75/100, open |
| Efficiency | Pass · paired scanner timing and output | Pass · paired format selection and output | Blocked · redundant work covered, cross-profile native cache test outstanding | Blocked · iPhone latency, buffers, seek, scroll and 1,000× target | 50/100, open |
| App coherence | Blocked · source connections pass, redraw unverified | Pass · fixture redaction, preview, stale selection and host guards | Blocked · simulator playback, fair ordering, persistence and isolation | Blocked · device upgrade, VoiceOver and control paths | 25/100, open |

### Paired timings

Linux x86_64, Node 24.24.0 and Python 3.12.16. Three independent runs per workload. Each run alternated baseline and candidate, discarded nine warmups and kept 51 samples per revision. Values below are medians of the three run medians and three run p95s, in milliseconds. Speed is the ratio of medians. Each JS run checks the same ordered media signature and stable per-version JSON. The Python harness checks the entire ordered format result. Cold clears the URL parser cache before a trial. Reuse leaves it in place. Workloads use synthetic input with no live network. The photo scan retains its 300-image inspection limit and all scans return at most 40 rows.

| Workload | Input | Median before → after | p95 before → after | Speed |
|---|---:|---:|---:|---:|
| Mixed scan | 60 | 0.670 → 0.383 | 1.490 → 1.065 | 1.75× |
| Mixed scan | 240 | 1.930 → 1.089 | 3.456 → 2.323 | 1.77× |
| Mixed scan | 600 | 4.959 → 2.609 | 9.416 → 6.990 | 1.90× |
| Photo scan | 60 | 0.191 → 0.133 | 0.434 → 0.311 | 1.44× |
| Photo scan | 240 | 0.609 → 0.360 | 1.298 → 0.707 | 1.69× |
| Photo scan | 600 | 0.941 → 0.579 | 2.504 → 1.574 | 1.63× |
| Formats, cold | 60 | 0.1542 → 0.0485 | 0.3201 → 0.0861 | 3.18× |
| Formats, cold | 240 | 0.7201 → 0.2159 | 1.2215 → 0.4632 | 3.34× |
| Formats, cold | 600 | 1.8362 → 0.5756 | 2.5264 → 1.1541 | 3.19× |
| Formats, reuse | 60 | 0.0517 → 0.0273 | 0.1509 → 0.0738 | 1.89× |
| Formats, reuse | 240 | 0.7029 → 0.1744 | 1.2151 → 0.3204 | 4.03× |
| Formats, reuse | 600 | 1.8061 → 0.5460 | 5.2956 → 1.0219 | 3.31× |

These are offline component timings. They exclude parsing live site HTML, rendering WebKit, network requests, SwiftUI layout, decoding media, thermal limits, power usage and real playback. No end-to-end speedup or 1,000× result has been established.

### Trace of the 32 proposal items

Every row passed its source check. Numbers refer to `Palladium/Views/ContentView.swift` in this patch unless another file is named. The final column is required before accepting the feature. An offline fixture does not establish a successful interaction on a device.

| ID | Connection reviewed | Remaining functional check or gap |
|---|---|---|
| Q1 | 1222, 1506, 3060 and `ytdlp.py` 1248 separate post identity, children and streams. Reused-slot fixtures pass. | Revisit an old post after a real site recycles its player. Check rotated addresses. |
| Q2 | 1452, 3963, 6664 share admitted and pending items across Tapes and Queue. | Swipe past loading and failed items. Check only one player is audible. |
| Q3 | 1484, 1691, 2423, 3229 protect jumps, hold the dragged order and let a ready alternative advance. | Stall the head, jump to it explicitly, retry and interrupt a swipe. Check cooldown and no displaced selection. |
| Q4 | 2039, 2070, 2909, 2957 cap initial scans at three and continuations at two, with one Python owner. | Run six websites including one blocked site. A rotated browser can reopen its listing. An arbitrary remote scroll cursor cannot always be restored. |
| Q5 | 1626, 2310, 2423 weight sites and topics and reserve every fourth ranked slot. | Verify all six equally ready sources appear within 12 automatic choices and record actual admission order under delays. A ranking slot cannot guarantee a ready item. |
| Q6 | 1129, 2364, 2495 sample real buffers and exclude stalls and seeks from watch time. | Prove five contiguous seconds or the remainder for six upcoming items and a 30-second request after 2.5 seconds of real playback. Measure low-power memory and data use. |
| Q7 | 1475, 3060, 6816 connect pull-to-refresh, seven-day suppression, history indexes and Show seen. | Cold launch, refresh, replay and clear history. Verify preloads never mark items viewed. |
| Q8 | 1348, 1490, 2660, 6554 report queue, website and image failures. | Trigger every end state, empty queue, cancelled seek and rotation. Verify the recovery action always works. |
| Q9 | 2235, 3178, 3558, 7062 cover late callbacks, paused state, search and isolated replay. | Visit every tab, sheet and browser. Confirm exact return position, query, audio and focus. |
| S1 | 1459, 2333, 2349, 6516 connect insertion, ordering, enable, delete and Undo. | Disable a source mid-scan. Verify remaining playback context and ordering. Source order controls launch order. Equal-weight mixer ties are randomized. |
| S2 | Startup uses explicit default, last chosen profile or a single populated legacy profile. No seeded site. | Try fresh, legacy, missing and all-disabled configurations on cold launch. |
| S3 | 2850, 4539, 4552 separate a profile's listing and permissions from constrained layout rules. | Confirm two accounts can reuse a method without sharing history, hidden layers, session permission or private URL data. |
| S4 | 5935, 5965, 5986 preview matches and reject stale or empty replacements. The inspector compares observations. | Teach multiple real cards and test a third after restart. A matching selector alone cannot prove the desired post. Arbitrary multi-step click sequences are outside this method. |
| S5 | 1584, 3106, 5240, 5418 preserve other posts and use bounded scrolling. Ad gaps and lazy rows pass fixtures. | Verify a real nested list, late insert, recycled slot, next page and anonymous restart. |
| S6 | 4614, 5935, 5986 connect target outline, layer, parent, temporary hide, confirmation and Undo. | Check hit boxes while zoomed or scrolled. A protected form or opaque cross-origin frame remains interactive. |
| S7 | 4420, 4571, 4791, 5645 inspect already exposed resources separately from login and verification. | Check inspection off and on with actual consent, sign-in and verification. Verify no acceptance or submission occurs. |
| S8 | 6554 and `ConsoleTabView.swift` 176 record numeric events, reasons, source summaries, seek and buffer timing. | Inspect the actual exported file for sensitive strings, false successes and omitted failure reasons. |
| M1 | 1533, 1584, 3861, 4833, 5172 handle poster swaps, preview rejection and in-place correction. | Check a genuine short, manual full link, delayed autoplay, no-match and two conflicting matches. |
| M2 | 3353, 4833, 6242 recognize and decode images. Offline mixed image fixtures pass. | Check animation, lazy WebP, wrong MIME, 401/403, oversized files and decode failure on hardware. |
| M3 | 1506, 2747, 5377 preserve post identity and filter all known gallery children. | Swipe across mixed children, bookmark one, rotate its URL and confirm replay and download use that exact child. |
| M4 | 2451, 3643, 3963 and the native surface route taps, holds, pinch, rotation and full screen. | Check gesture priority, cancelled touches, Reduce Motion, VoiceOver and fit reset. |
| M5 | 2637, 2660, 4150 connect seek warming, preview, buffered ranges and pause restoration. | Check rapid scrubs, interrupted seek, delay feedback and unseekable live content. The new seek time records completion of the seek, not first rendered frame. |
| M6 | 3861, 6375, 6581 connect captions, creator, tags, evidence, help and original link. | Test long and missing text, large type, accessibility labels and explicit browser return. |
| N1 | Tab tags at 338–496 and `SettingsTabView.swift` 187–194 give five tabs and a nested Console. | Check tab bar clearance, keyboard, timeline, rotation and navigation state. |
| N2 | 3768 and 3861 put source controls and search above the feed and common actions beside it. | Check the five rail buttons, one-tap bookmark, corrections, audio and download handoff. |
| N3 | 3558 renders two columns of previews with local search and accessible descriptions. | Check no headings or metadata over populated tiles, query/scroll restoration and the tapped target in Tapes. |
| N4 | 1431, 1437, 1931, 2310 connect local likes, reduced suggestions, live filtering, post, directory and host exclusions. | Test Undo, profile boundaries and CDN token rotation. Verify the confirmed directory excludes descendants but allows similarly named paths and unrelated hosts. The picker offers an existing directory up to five levels deep. |
| N5 | 1065, 1272, 1285, 6284 separate site fragments, creator handles and explicit interests. | Verify imported weights, manual tags, captions and accented or mixed-language handles. |
| L1 | 2210, 2235, 6722 clear active work, artwork, search and indexes by profile. | Switch accounts during video, artwork and DOM work. Confirm no old callback paints or plays. |
| L2 | 6722, 6948 and `SavedDownloadsTabView.swift` 21 separate lists, playlists, read-only History and Downloads. | Verify file readback, reorder, remove, error recovery and preservation of old files on a disposable install. |
| L3 | 2747, 2778, 3861, 7062 separate saved identity, selected stream and replay. | Test expiry. A renewed gallery URL must match the saved resource after removing known volatile tokens. If no stable match exists, show a retry instead of a neighbor. |
| L4 | 966, 6406, 6881 and both project formats preserve optional source fields and Build 10 identity. | Run an actual Build 9 upgrade and check old bookmarks, settings, session choices, source order, localization and empty states. |

### Reproduce and finish verification

From a disposable checkout of this commit with the reference available locally, run the portable suite and benchmarks. Each line of benchmark JSON contains a pair of [median, p95] values per version in baseline-first order.

```sh
set -e
base=d744993f5966f5c147ec60836b7ab15ba7df7a0c
python3 -m unittest discover -s scripts/python_tests
node scripts/test_portrait_scan.cjs
node scripts/test_reel_recovery.cjs
for round in 1 2 3
do
  node scripts/bench_scan.cjs "$base"
  python3 scripts/bench_variants.py "$base"
done
```

The native checks require a Mac with full Xcode 26.6 for this adapter, an installed iPhone simulator runtime and the repository dependencies. The isolated simulator harness uses a fresh bundle ID for each run and removes only its own probe on exit. Its loopback server and extraction doubles cannot certify actual website access. Run in order and stop at the first failed command.

```sh
set -e
python3 scripts/test_short_routes.py
python3 scripts/test_diagnostics.py
python3 scripts/feed_test/run.py
bash Xcode26/build.sh
```

A successful final command copies an unsigned test IPA to the Mac's Downloads folder. No workflow or release is needed. The macOS commands were not executed here. The paired device test must use the same iPhone, network conditions, media and account fixtures across revisions. Record cold and warm first-frame times, next-swipe waits, stutters, six individual buffer depths, seek-to-render times, timeouts, memory and bytes transferred. Report median and p95 plus failures. Do not equate media preparation with first frame.

1. Install over disposable Build 9 data. Repeat cold launch and switch profiles during active work.
2. Run six equally ready sources, then make one slow, one gated, one duplicated and one delayed. Record the first twelve shown and the reason for each skip.
3. Teach a repeating listing. Cross an irregular ad gap and a delayed page. Restart, retry and verify continuation with and without session permission.
4. Check a hover teaser, real short, late video, photo, GIF, WebP, carousel and live item. Correct an ad and thumbnail from the feed, then reopen the same post.
5. Interrupt a seek, swipe through failure, jump from Queue, hold both edges and center, rotate, pinch and navigate every sheet. Check only one player speaks.
6. Verify topic hygiene, negative feedback, viewed suppression and read-only history. Test both profiles, replay, folders and the specific download URL.
7. Verify prompt interaction and the redacted JSON. Record the commit and build ID. If any gate fails, retain evidence and return to the reference checkout using a separate worktree. Keep real profiles and downloads out of rollback testing.

## Earlier build notes

The sections below describe prior revisions. Use the Build 10 controls and privacy boundaries above for current testing.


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

