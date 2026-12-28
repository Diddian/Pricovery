# Pricovery roadmap

Updated 28 December 2026 · [Development branch](https://github.com/Diddian/Pricovery/tree/discover) · [Build 10 product contract and test ledger](PRICOVERY.md) · [Build and verification](#build-and-verification)

**The goal is one private feed that keeps moving.** Add a site, see the first usable post, swipe through a mix of sources and return to exactly the same place. If the site shows covers, trailers or the wrong media, teach Pricovery once. Reuse the layout across profiles while keeping accounts and activity separate.

This is a plan based on [Build 10 at b207ab1](https://github.com/Diddian/Pricovery/tree/b207ab14df17921c96b12491638e7fb78d85b7c8). The numbered builds are proposed milestones. An open box means there is work or verification outstanding, including for features that already have a partial implementation. No dates or speedups are promised.

| Milestone | Outcome | Depends on |
|---|---|---|
| [11 · Continuity and privacy](#build-11) | Change sources without losing playback, isolate accounts, measure stalls and recover safely. | Reproduce the Build 10 behaviour and preserve existing data. |
| [12 · Website teaching](#build-12) | Prove a lesson works on an unseen post and recover when a site changes. | Stable media identity, session boundaries and source diagnostics from 11. |
| [13 · Personal discovery and Library](#build-13) | Explain the mix, find more relevant posts and replay exact saved media online or offline. | Reliable retrieval, profile storage and the versioned lessons from 12. |
| [14 · Playback and polish](#build-14) | Extend the player, make the app accessible and prove performance on real devices. | Shared controls, Library ownership and measured baselines. |

**Release order.** P0 protects privacy, data, playback and recovery. P1 completes a core journey. P2 extends the product. Fix a P0 regression in any shipped path before expanding scope. Record the commit, test, environment, measured result and remaining limitations beside each completed item. A source assertion alone cannot close a device interaction.

## The experience across screens

1. **Start.** A new install opens blank. A returning user gets the explicit default or last profile, subject to its lock. Accept a website, listing, post or direct media URL. Never supply a default website.
2. **Watch.** Tapes owns the current position. Explore displays a title-free two-column preview grid. Queue shows current and upcoming items in the same order as Tapes. Tapping either view opens the exact post and child. Going back restores the query and scroll anchor.
3. **Correct.** Tap the caption for the full description, creator, tags and original post. On Tapes, put a small format badge beside the site for photos, animations and carousels. Show the current child number on carousels. Keep the populated Explore grid free of labels. Keep Like, Exclude, Bookmark, Full screen and More on the action rail. More contains Queue, Correct this media, Download, Suggest less, sound, fit, original website, teaching and diagnostics. Long press explains a tool without firing it.
4. **Save.** Bookmark stores an online reference. Download makes a file. An offline playlist explicitly requests local copies. History stays read-only. Replaying a saved item suspends Tapes and restores it on exit.
5. **Manage.** Use one Sources sheet to add, enable, reorder, teach and remove. Swipe to remove with Undo. Tapes, Explore, Download, Library and Settings stay the five tabs. Console stays under Settings. Use the same verbs and icons in every entry point.

### Shared implementation decisions

| State | Owner and rule | Code to start from |
|---|---|---|
| Feed and selection | One ordered catalog per active profile. Keep selected post, child, resume time and user intent independent of the current stream address. Late results must match the profile and request generation. | [Feed model, pager, Explore and Queue](Palladium/Views/ContentView.swift) |
| Media | A post has a stable source and post key. Each child has its own identity. Poster, preview, original post, current stream and local file have different roles. Re-resolve expiring streams at use time. | `PricoveryClip`, `PricoveryFeedModel` and [Python extraction](Palladium/Services/Python/palladium_ytdlp/ytdlp.py) |
| Site access | The profile owns sign-in, sources and extraction consent. A reusable rule stores structural information for one HTTPS host and layout. | `PricoverySessions`, `SitePrivacy`, `PortraitScanner` and [filter conversion](scripts/pricovery_filters.py) |
| Personal state | One profile owns online collections, preferences, viewing, recommendations and future private downloads. Keep device-wide legacy files visibly separate. | `PricoveryBookmarks`, [Library](Palladium/Views/Tabs/SavedDownloadsTabView.swift) and [Settings](Palladium/Views/Tabs/SettingsTabView.swift) |
| Diagnostics | Use numeric, session-local events for sharing. Keep sensitive data out of persisted logs. | [Console](Palladium/Views/Tabs/ConsoleTabView.swift) and [log writer](Palladium/Services/Logging/ConsoleLogStore.swift) |

Keep the existing owners while separating storage, playback and site logic into testable components. Avoid a second source of truth in a new tab or player. Preserve upstream Palladium history, credits and [GPLv3](LICENSE).

## Build 11

**Continuity and privacy.** Start here. Source edits currently call `resetFeed()`, a busy download can disable the player, and viewing history writes and verifies the collections file on the main actor. The ready-first queue, profile-specific WebKit stores, local feedback and six-slot buffering already exist. Preserve those behaviours while closing the gaps below.

### Feed and playback

- [ ] **11.01 · P0 · Keep playback through source edits.** Replace full resets with changes scoped to the affected source. Cancel its scans and discard late results. Reorder future choices only. If the active source is removed, advance once to an eligible item. **Prove it** by watching B, pausing A, moving F first, removing C and undoing. B keeps its time, sound, child and place. A contributes no further posts.
- [ ] **11.02 · P0 · Refresh without a blank screen.** Stage a new batch while retaining the visible item and usable queue. Swap at a stable boundary when fresh items are available. On timeout, offline mode or zero new results, keep usable posts and offer retry. Pulling down refreshes only at the top. **Prove it** with an empty replacement, delayed second response and a profile switch during refresh.
- [ ] **11.03 · P0 · Never trap a swipe.** Make queued, resolving, buffering, ready, playing, paused, needs input, failed and exhausted states visible and actionable. Let swipes and explicit Queue jumps reach pending or failed items. Prioritise a chosen item until the user moves. Automatic order may promote a ready alternative after a bounded wait. **Prove it** by stalling the head, swiping both ways, retrying and jumping to the stalled item. No duplicate page, silent jump or second audio track.
- [ ] **11.04 · P0 · Separate playback from extraction.** A download, package update or busy interpreter may defer new extraction. Keep prepared native media available. Maintain one audible player, cancel abandoned work and restore intentional pause on return from a sheet, browser, Library or phone call. **Prove it** by playing buffered posts during a download, rotating and unplugging headphones. Never resume sound unexpectedly.
- [ ] **11.05 · P0 · Give each source a turn.** Keep independent continuation positions and a bounded share of the pending queue per source. Start with the existing three initial scans, up to two refills and one Python owner. Prevent fast sites from filling every slot. Reserve every fourth automatic choice for an under-served ready source, with random ties. **Prove it** with six equally ready sites represented in the first 12 automatic selections. Repeat with one blocked and one slow. The others keep moving. Count actual played selections as well as candidates.
- [ ] **11.06 · P0 · Protect media identity.** Preserve an exact child on a mixed photo, GIF and video carousel even after order changes, redirects or renewed media URLs. Keep the original post separate from the direct download target. Never substitute a neighbouring child, preview or generic homepage. **Prove it** by bookmarking two children separately, renewing the stream, opening both and downloading the intended one. If identity cannot be verified, offer a retry.
- [ ] **11.07 · P1 · Restore context.** Store a small per-profile checkpoint after playback advances and on interruption. Restore post, child, timestamp, pause state, query, grid position and fit after relaunch where still available. Avoid restoring transient URLs or private-mode activity. **Prove it** with an expired stream, a deleted source and returning from Explore after a rotation. Give a clear explanation if exact restoration fails.
- [ ] **11.08 · P1 · Fix seen-content controls.** Retain seven-day suppression by default. Scope Show seen to the current view and offer an obvious return to Unseen. Record actual viewing only. History clearing, resetting recommendations and removing exclusions are separate operations. **Prove it** by refreshing twice, switching profiles, relaunching and confirming that unseen preloads and private sessions never appear in history.

### Playback budget and storage

- [ ] **11.09 · P0 · Spend preload capacity on usable media.** Aim for five contiguous seconds or the remaining duration of each of the next six videos. A decoded photo counts separately. Track actual buffered ranges, first displayed frame and stalls. After 2.5 seconds of advancing playback request up to 30 seconds ahead. Neither seeking nor waiting earns watch time. **Prove it** with a gap in the middle of a buffered range, a two-second clip, HLS, a stalled MP4 and a mixed queue. A player object alone cannot establish readiness.
- [ ] **11.10 · P1 · Adapt to device conditions.** Add separate Wi-Fi, cellular, roaming where detectable, Low Data Mode and Low Power Mode policies. Offer a manual low-data override when the connection is ambiguous. Start with a playable lower rendition when available and upgrade during sustained viewing. Reduce speculative work under memory, thermal and bandwidth pressure. **Prove it** by changing network mid-clip and logging bytes used, stalling and ready depth. Never force a quality change on a single-format source.
- [ ] **11.11 · P1 · Share work safely.** Reuse decoded artwork, frames and in-flight requests across Tapes, Explore and Library within a profile. Bound the cache by bytes, honour expiry and cancel when the last consumer leaves. Keep useful preparation going while the user browses an in-app menu. Stop audio and unnecessary work on backgrounding or lock. **Prove it** by revisiting the same grid, simulating a memory warning and changing accounts on the same host. No private preview may cross profiles.
- [ ] **11.12 · P1 · Seek accurately.** Enlarge the timeline while dragging. Show played time, dark-grey contiguous buffer ranges and remaining duration. Use a low-resolution preview with a delayed loading indicator, prioritise the latest timestamp and warm up to five seconds there when supported. Release commits once. Cancel restores the old position and pause state. **Prove it** with rapid reversals, unseekable live content, a failed seek and changing posts during a seek.
- [ ] **11.13 · P0 · Remove disk work from scrolling.** Move history encoding, verification, large image reads and disk writes off the UI thread. Serialize writes per profile, coalesce repeat updates and keep the last valid file until a replacement is verified. Protect files, bound download and decoded image sizes before large allocations, and report persistence errors honestly. **Prove it** with 1,500 history entries, low storage, interrupted writes, overlapping like and bookmark taps and a profile switch. Compare frame times and data integrity before and after.

### Privacy and release safety

- [ ] **11.14 · P0 · Enforce profile ownership.** Carry the owning profile through queue entries, download requests, retries, imported cookie choices, link history, notifications and files. Separate new downloads per profile. Present previously shared files in a clearly identified legacy area with explicit import. **Prove it** with two profiles on the same domain and a download completing after a switch. Opening a deep link, notification or share extension cannot display or write to the wrong profile.
- [ ] **11.15 · P0 · Protect sensitive data throughout its lifetime.** Keep secrets in the Keychain and private profile records in protected storage. Reserve preferences for non-sensitive flags. Avoid persisting signed URLs and minimise saved navigation parameters while retaining functional IDs such as `?Id=`. Remove temporary cookie and media files on cancellation, completion and recovery from unexpected termination. Validate every destination on navigation, redirects and media handoff. Pass only matching cookies to approved HTTPS requests. Keep authorization headers bound to the approved origin. Treat page messages as untrusted input. Validate the frame, origin, document and action before a native operation. **Prove it** with synthetic credentials, rotated tokens, a cross-origin redirect and a message from a stale document. Confirm that no unrelated destination receives the credentials. Inspect local files, preferences, backups, logs and exports for unintended copies.
- [ ] **11.16 · P0 · Give access an expiry and an exit.** Add an optional app lock and optional per-profile Face ID lock with a system authentication fallback. Cover sensitive views in the app switcher. Provide a per-site dashboard for sign-in data, permission to use a session for extraction, filters, hidden elements and shared methods. Revoking use must stop new authenticated work. Clearing local website data and deleting a profile need separate confirmations showing scope. **Prove it** by cancelling authentication and deleting one test profile during a scan. Release its WebKit views and store, clear owned state and preserve the other profile. Explain that clearing local data cannot revoke a remote account.
- [ ] **11.17 · P0 · Offer private browsing.** Use an ephemeral browser and isolated temporary queue. Avoid history, learning, saved sessions, persistent lessons and persistent cache entries. Ask before an explicit download or bookmark leaves private mode. **Prove it** by closing, force quitting and reopening. The activity must leave no personal feed record. Tell users that websites still receive their network requests.
- [ ] **11.18 · P0 · Make one safe diagnostic file.** Strip addresses, queries, titles, tokens, cookies, headers, account names and raw page text before console persistence. Keep one opt-in JSON export with temporary source numbers, stage timings, counts, failure reasons, app build, commit and OS. Give clear, separate controls for sensitive developer logs. **Prove it** by causing failures with synthetic marker strings, then checking rotated logs, on-screen output and exported files. Clear must remove old exports as well.
- [ ] **11.19 · P0 · Make test builds reproducible.** Pin third-party actions, frameworks, runtimes and filter snapshots to reviewed revisions and verify fetched assets. Record versions, digests and the exact code revision. Align workflow titles, artifact labels, app metadata and IPA filenames. Avoid packaging a different branch by mistake. **Prove it** by rejecting a mismatched fixture digest and checking the archive, app, icon, extension, bundle IDs, included engines and reported build number.
- [ ] **11.20 · P0 · Preserve upgrades.** Test fresh install, Build 9 to 11 and Build 10 to 11. Migrate versioned records without silently falling back to an empty profile on decode failure. Retain the prior data until readback succeeds. Preserve explicit defaults, old session permissions, playlists, exclusions, source order and user-entered tags. **Prove it** by interrupting a migration and resuming it twice without duplicate or lost records.

## Build 12

**Make teaching durable.** A website can expose useful media while a banner is still visible. The browser should distinguish the displayed element, linked post and actual stream. A match count is useful evidence. Playback on a different post proves more.

- [ ] **12.01 · P0 · Recognise entry points.** Accept bare domains, mobile sites, listing routes, posts with query IDs, direct media and playlists. Preserve query identity and same-document changes. Keep `www.sample.test/video?Id=`, `?id=1`, `?id=2` and `m.youtube.com/shorts` in regression fixtures. **Prove it** on URL changes, mobile canonical links, reused DOM nodes and a genuine empty directory. Never insert an entire website as a feed card.
- [ ] **12.02 · P0 · Let the user uncover and choose.** In Hide Distracting Items, outline the visible object, choose a parent or child, hide it, repeat, undo or restore. Keep temporary hides separate from saved per-profile rules. Let the media inspector open a thumbnail destination and select a supported exposed stream as an example. Offer a read-only comparison before and after the user acts. Identify which poster, link, player or request was detected even if a banner obscures the player. Keep raw addresses out of shared diagnostics. **Prove it** with two opaque covers, a pointer-transparent overlay, a moving target, zoom, rotation and an iframe. When the inner document is inaccessible, offer the frame or observed media list and explain the limit.
- [ ] **12.03 · P0 · Distinguish posts from previews.** Compare a second observation after lazy loading. Keep a still visible while resolving its linked video. Support Auto, Full links and Inline. Preserve genuine short clips, still photos, animated GIF/WebP, mixed carousels and landscape video. Let users mark a thumbnail, real photo, preview, ad or live stream. **Prove it** with a hover trailer, delayed full video, broken poster, authentic short and a standalone photo on the same site. Never classify by duration alone.
- [ ] **12.04 · P0 · Test before replacing a lesson.** Pick the repeating card, media, detail link and scroll container. Show changes in URL structure, media attributes and parent elements between two examples. Test the proposal on an unseen third post. Offer a single-post action when there are too few examples. **Prove it** by changing a card while the picker is open. Prevent stale selection, zero-match replacement and instructions that store an account URL, arbitrary script or token.
- [ ] **12.05 · P0 · Continue through gaps.** Resume from the saved listing, observe nested scrollers and delayed loads, retain new IDs from recycled slots, and follow supported next-page links. Use bounded retries and backoff. Distinguish no movement, duplicates, blocked access, end of results and slow loading. **Prove it** with variable ad gaps including several adjacent ads, a delayed insert, a three-slot recycled feed and a source that loops forever. Other sites must continue.
- [ ] **12.06 · P1 · Recover a changed website.** Store versioned, reversible methods per exact host and layout. Track local success rate, most recent success, sample count and latency for each route. If a method degrades, try an allowed alternative and retain the last working version. Offer comparison, retest, rollback and forget. **Prove it** across a relaunch and two profiles after a layout change. A temporary outage, access prompt or unavailable account must never erase a working method.
- [ ] **12.07 · P0 · Make filtering honest.** Show the installed StevenBlack and EasyList snapshot, supported WebKit rules, rule scope and exceptions. Distinguish network blocking from cosmetic hiding. State that WebKit rules cover configured in-app web views and provide no device-wide DNS service. Offer a temporary site exception for diagnosis. Prefer an unambiguous reject-optional choice. Leave login, payment and verification decisions interactive. **Prove it** with consent in multiple languages, an ambiguous prompt, an ad, a legitimate player and a required sign-in. No silent consent or widening of session permissions.
- [ ] **12.08 · P1 · Make failures fixable in place.** Give each source a health view with last success, accepted posts, duplicates, skipped previews, consent state, playback failures and the next action. Offer retry for that source, open the relevant page, teach, undo or pause. **Prove it** by repairing one failing site without losing the selected clip from another. A second profile may reuse a structural lesson while its cookies, private listing, feedback and blocked elements stay separate.

## Build 13

**Personal discovery and Library.** Build 10 already mixes sources, learns local tag and site weights, remembers feedback and filters the loaded catalog. The next step is to change what an enabled source retrieves, with the user's knowledge and control.

### Recommendations and search

- [ ] **13.01 · P1 · Explain the mix.** Add Why this post? under More. Show the real reasons for selection, such as a preferred creator, a topic, source priority, an under-served source or a ready alternative to a stalled item. Include a direct way to adjust each relevant preference. **Prove it** by comparing the explanation to the actual recorded selection reason. Avoid claiming knowledge of the website's own algorithm.
- [ ] **13.02 · P1 · Tune interests.** Provide a discovery slider from familiar to exploratory, editable preferred and reduced topics, creator follow, mute and exclude controls, and a per-profile map linking sites, creators and tags. Decay old implicit weights gradually. Manual preferences stay until edited. **Prove it** with two profiles trained on different subjects at the same sites. Resetting learned weights preserves explicit follows, tags, saved items and exclusions.
- [ ] **13.03 · P0 · Learn from deliberate actions.** Separate explicit Like, Suggest less and Exclude from watch time, quick skips and repeat viewing. Ignore loading, buffering, failed playback, ads, accidental swipes, scrubbing, interruptions, private browsing and paused time. Keep handles with underscores intact and remove URL fragments and boilerplate from inferred topics. **Prove it** using paired event sequences with identical elapsed time but different actual play time. Disabling implicit learning still permits explicit feedback. Never submit reactions to an external account without a separate user action.
- [ ] **13.04 · P1 · Retrieve relevant candidates.** Discover supported category, tag, creator and search pages on enabled sites. Default to local ranking. Let the user opt in per source before sending a search term, show the term and destination, and remember the choice only in that profile. Bound the number of requests and back off on errors. **Prove it** with a controlled source where a desired topic is absent from the homepage. Opt-in retrieves a new relevant post. Opt-out sends no inferred term, history or preference map.
- [ ] **13.05 · P1 · Search by scope.** Search loaded posts immediately in Explore. Offer separate filters for current sources, Bookmarks, Liked and offline items. A remote search must be explicit. Preserve the two-column preview-only grid, creator handles, search term and scroll position. **Prove it** by filtering across mixed languages, opening a carousel result and returning to the same tile. Distinguish no local match from an unavailable site.
- [ ] **13.06 · P1 · Suppress repeats across sites.** Start with stable links and trusted provider IDs. For already available media, evaluate optional on-device similarity checks for reposts without fetching entire clips to compare them. Preserve alternate sources and let the user reveal or correct a duplicate group. **Prove it** on URL rotation, a repost, a different edit with the same cover and two episodes by the same creator. Never destroy saved media based on similarity.

### Collections and offline use

- [ ] **13.07 · P1 · Use one player contract.** Share Tapes controls with Library replay wherever the media supports them. Match mute, timeline, preview, speed, fit, full screen and accessibility. Replay has a separate position and returns to the original feed without changing its order or learning history. **Prove it** by pausing Tapes, replaying an expired saved child, seeking, closing and resuming the original post.
- [ ] **13.08 · P1 · Organise and resume.** Keep Liked and Bookmarks automatic, History read-only, and user folders and playlists editable. Add Watch later and Continue watching with timestamps, completion state and removal. Support rename, rearrange, remove from list and Undo. Allow playlist autoplay with a visible stop control. **Prove it** by placing the same item in two lists, removing one list and reopening offline. The other list and original bookmark remain.
- [ ] **13.09 · P1 · Make offline use explicit.** Offer offline playlists for eligible content, with estimated size, Wi-Fi-only option, progress, pause, retry, cancellation and free-space checks. Reuse an existing file in the same profile. Distinguish removing an offline copy from removing a bookmark or deleting a personal file. **Prove it** in Airplane Mode, under low storage, after a restart and with one unavailable playlist entry.
- [ ] **13.10 · P0 · Back up and restore safely.** Offer an optional encrypted export using established platform libraries. Show what is included before exporting. Exclude credentials, cookies, private sessions, signed stream links, caches and raw logs. Preview conflicts, validate the archive, import into staging and allow rollback. **Prove it** with a wrong password, damaged archive, interrupted restore, duplicate IDs and a successful round trip. Existing profiles remain intact after every failed attempt.

## Build 14

**Playback, accessibility and optional reading.** Extend the common player after the earlier journeys are stable. Keep features discoverable in More and Settings without crowding the feed.

- [ ] **14.01 · P1 · Consistent gestures and motion.** Tap video to pause, hold either edge for temporary 2×, hold the centre to hide overlays, use Full screen for a persistent toggle and pinch to fit or fill. Horizontal swipes move through carousel children. Vertical swipes move through posts. Scrubbing takes priority on the timeline. Keep landscape video centred. **Prove it** with cancelled holds, rapid rotation, gallery edge swipes, dismissed menus and Reduce Motion. Every temporary state must release cleanly.
- [ ] **14.02 · P1 · System playback.** Add Picture in Picture and AirPlay where supported, explicit audio-route feedback, playback speed preferences, a sleep timer and captions with language and style choices. Restore the user's selected speed after temporary 2×. **Prove it** across headset disconnect, calls, timer expiry, missing caption tracks, profile lock and return from Picture in Picture. Keep one audio owner.
- [ ] **14.03 · P0 · Accessible navigation.** Test VoiceOver labels, actions and focus return, Dynamic Type, contrast over light and dark imagery, touch targets, safe areas and keyboard dismissal. Provide button equivalents for gesture-only controls. Respect Reduce Motion and Reduce Transparency. Localise visible text including errors and privacy prompts. **Prove it** by adding a source, teaching, playing, saving and undoing without relying on colour, visual-only badges or long presses.
- [ ] **14.04 · P2 · Read alongside media.** Offer opt-in article cards and an on-device reader. Show publisher, date and original link. Allow topic and region selection without assuming location access. Explore optional on-device summaries, clearly labelled and linked to the source. Keep retrieved page text separate from app instructions. **Prove it** with a missing date, unavailable model, offline mode, unsupported language and a restricted article. Keep the original accessible text available. Never invent missing content.
- [ ] **14.05 · P1 · Validate sustained use.** Run long mixed sessions on physical devices with fast and slow connections, six sites, delayed images and interruptions. Measure responsiveness, memory, energy, cache size and network consumption. **Prove it** with a repeatable 30-minute session and a cool-down. Compare with the baseline on the same handset. Check that the player count, retained web views and temporary files return to the expected bound after tab changes, source removal and profile switches.

## How to measure success

These are proposed targets. Compare the same device, OS, revision pair, fixture set, network and power settings. Separate cold and warm runs. For repeated timing tests, collect at least 50 samples per case and publish sample count, median, p95, failure count and exclusions. Count timeouts separately so a fast median cannot hide failures.

| Journey | Start and finish | Target |
|---|---|---|
| Button feedback | Tap to visible acknowledgement, including a pending state | p95 under 50 ms |
| Warm Tapes transition | Swipe selection settles to the first displayed moving frame of a preloaded video | p95 under 100 ms |
| Cached Explore | Tap the tab to the first usable screen of cached tiles | p95 under 100 ms |
| Warm seek | Release to the correct frame on a buffered, seekable asset | p95 under 150 ms |
| Scrolling | Attempt to advance while a later queued post exists | Zero swipes blocked by network or player state |
| Audio ownership | Sample all players during every tab, replay, lock and interruption transition | At most one audible, zero when suspended or locked |
| Motion | Inspect frame pacing on a supported 120 Hz device under normal conditions | Aim for 120 Hz where available. Record hitches separately at 60 and 120 Hz. |
| Preload | Sample contiguous seconds by upcoming slot, accounting for short clips and decoded images | Six eligible slots with five seconds each or the remaining duration under controlled conditions |
| Source variety | Log automatic choices with equal supply, then repeat with slow and inaccessible sites | All six ready sites within 12 automatic selections. No inaccessible source can deadlock the feed. |
| Privacy | Switch between profiles during delayed network, storage and player callbacks | Zero foreign posts, files, previews, audio, account data or diagnostic secrets |

Also record cold first-frame time, stall ratio, bytes per watched minute, speculative bytes discarded, battery and peak memory. Establish device baselines before setting further thresholds. Report measured changes and regressions. Scanner benchmarks alone cannot establish playback speed.

## Build and verification

### Carry forward the 32 Build 10 checks

Use the [original case descriptions and remaining device checks](PRICOVERY.md#trace-of-the-32-proposal-items) as the regression suite. Record each case separately. The following crosswalk connects those checks to new work.

| Existing cases | Exercise | Roadmap items |
|---|---|---|
| Q1, M3, L3 | Identity, carousel children, exact replay and download | 11.06, 13.06–13.09 |
| Q2, Q3, Q8 | Every queue position, slow items, explicit jumps, errors and recovery | 11.02–11.04, 12.08 |
| Q4, Q5, S5 | Six sources, balanced choices and continuation through gaps | 11.05, 12.05, 13.01 |
| Q6, M2, M5 | Buffer depth, mixed image decoding, seeking and memory | 11.09–11.13 |
| Q7, Q9, S1, S2 | Refresh, seen posts, tab state, source edits and startup | 11.01–11.02, 11.07–11.08, 11.20 |
| S3, S4, S6, S7, M1 | Shared lessons, covered players, real posts and protected prompts | 12.01–12.07 |
| S8, L1, L4 | Diagnostics, account isolation, settings and migration | 11.14–11.20, 12.08 |
| M4, M6, N1, N2, N3 | Gestures, captions, tabs, tools and grid | 13.05, 13.07, 14.01–14.03 |
| N4, N5, L2 | Feedback, clean topics and collections | 13.01–13.03, 13.08–13.10 |

### One end-to-end acceptance run

1. On a disposable install create Science and Anime with different sessions on the same test host. Give Science six sources. Include one slow site, a mobile short directory, a query feed, linked thumbnails, a rotating carousel and a nested scroller with variable ad gaps.
2. Teach a linked thumbnail with two examples. Verify a third post, relaunch, then change the test layout. Record which method worked and confirm rollback. In Anime the structure is reusable and Science's session, listing, hidden layers and activity are absent.
3. In Science force a slow head, jump to it, swipe past it and scrub a ready post while starting a download. Pause a different site. Open Explore, search a creator and return to the same tile. Verify the queue, timeline and audio owner after each step.
4. Save the second carousel child. Change its temporary URL and reorder the carousel. Verify the same media in Library, in the selected playlist and in the completed download. Check an unavailable child has an explicit recovery state.
5. Interrupt a save, enter private mode, lock, background, relaunch, change profile and export diagnostics. Inspect for foreign data and synthetic secret markers. Test a failed restore on a copy. Keep real accounts and browsing history out of test evidence.

### Reproduce the baseline

Run the portable checks in a clean checkout of the exact revision under test. Add a failing case for each reproducible regression and rerun the same workload after the change.

```sh
set -e
python3 -m unittest discover -s scripts/python_tests
node scripts/test_portrait_scan.cjs
node scripts/test_reel_recovery.cjs
node scripts/bench_scan.cjs
```

Run the following on a Mac with a compatible full Xcode installation, an iPhone Simulator runtime and the documented dependencies. The last line uses the [local Xcode 26.6 adapter](Xcode26/README.md) and packages committed HEAD. The local packaging command does not run the simulator probe for you.

```sh
set -e
python3 scripts/test_short_routes.py
python3 scripts/test_diagnostics.py
python3 scripts/feed_test/run.py
bash Xcode26/build.sh
```

Check the resulting unsigned IPA with [the archive verifier](scripts/verify_pricovery_ipa.py). Test the signed installation on a disposable device before claiming a device pass. Keep a direct IPA, source commit, version, checksum and test evidence together. A test build does not authorise a public release.

### When GitHub Actions is slow

The [unsigned IPA workflow](.github/workflows/build_ipa.yml) first requests a `macos-26` runner for `playback`. The dependent `build` job requests `xcode-27` only after playback passes. The 18-minute playback timeout applies to execution. Increasing it cannot supply a missing runner. Record time spent waiting for a runner separately from checkout, simulator boot, testing, dependency installation, compilation, archive and upload.

| Observation | Next action |
|---|---|
| Queued, no executed steps and a hosted runner acquisition error | Save the run link and infrastructure notice. Avoid duplicate dispatches. Use the documented Mac route on the same code revision when a compatible Mac is available. |
| Simulator started and a fixture failed | Preserve the failing case and inspect its first failed assertion on the same revision. Keep playback checks enabled. |
| Build started and failed | Identify the failing dependency, compiler, archive or verification step. Reproduce that stage before editing unrelated code. |
| Artifact exists | Verify the actual IPA filename, internal app identity and version. Report a stale outer artifact label separately. |

**Incident record, 28 December 2026.** [Run 23](https://github.com/Diddian/Pricovery/actions/runs/52201658107) and [run 24](https://github.com/Diddian/Pricovery/actions/runs/52254617850) targeted `discover` at `b207ab1`. GitHub cancelled playback after 15m 00s and 15m 01s respectively. Both runs reported repeated hosted runner acquisition failures and a macOS ARM64 capacity notice. Neither executed the simulator or packaged an IPA. [Run 22](https://github.com/Diddian/Pricovery/actions/runs/52199269245) reached a playback assertion on an earlier revision. Verification of the revised test remains open.

### Evidence for each milestone

For every changed task, keep a short record with the roadmap ID, prior and candidate commits, device and OS, reproducible steps, expected result, observed result, measurements, limitations and rollback instructions. Distinguish source checks, synthetic fixtures, simulator results and physical-device observations. Re-run all affected journeys and the 32 original cases before marking a build ready. Document unresolved failures even when unrelated cases pass.
