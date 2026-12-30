# Pricovery R6 build 19 acceptance ledger

This is a source-only checkpoint from the exact published build 18 review commit `c1a1d608ec47627d1189ec57736605d5ad453bb6`. The verified build 18 tree is `9f4c63e6eb35deb26315638fc591c0e1e9141d4a`, with R5 parent `9f3b95f0956bb99aaf201364c767e1697888b681`. The earlier R6 checkout remains independent. Its swipe observation, adaptive method ranking, early artwork and continuation checks were reconciled with the build 18 source model rather than reapplied as a replacement. This ledger covers the Build 19 source candidate. The original workspace remains independent.

## Case families

The engineering review defines 58 cases. These rows separate portable evidence from native and physical acceptance. Green means a detached page advanced and five distinct new videos decoded frames across at least three advances. It describes the observed run, and the site can still later exhaust, expire or present a prompt.

| Cases | Build 19 source changes and evidence | Remaining acceptance |
| --- | --- | --- |
| A01–A08 | Teach and Correct use scoped listing/profile methods. Confirmation checks the current document or feed generation. Teach writes the source registry before dismissal and restores its previous method and permissions if the save fails. Correction keeps the pair picker open on failure. The exact build 18 shared-cover fixture dropped a standalone photo; build 19 retains it and keeps both post identities. An explicit hide applies only to the thumbnail in that source. A valid shared-post pair teaches the observed full-post route. An unrelated pair records only the explicit association and asks for better evidence before generalizing. | Run Teach and Correct through detached refresh, changed identifiers, signed-token rotation, cold launch, undo and save rejection. Exercise independently configured same-host sources and a new profile. |
| B01–B10 | Feed validation requires two decoded presentation times. Queue jumps no longer move an unvalidated prefix into the feed. Explore and Queue identify unverified entries, and failed preview can retry. Site artwork takes precedence; decoded early artwork rejects blank or solid placeholders and is keyed by profile, post, media and gallery child. The 50-transition Shorts fixture fails on build 18’s first stale-poster ID; build 19 passes all 50. The extractor verifies the requested ID, and the generic DOM fallback requires a matching post or an explicit taught player. | Native AVFoundation across valid images, silent video, HLS, audio-only media, protected and broken transports, and actual authorized Shorts playback. |
| C01–C09 | All enabled sources get a refill obligation at the fifth-last item. Busy sources keep their pending visits. Revisiting an anchor does not repeat completed rounds, crossing distinct examples does not count as a stall, and warm inventory stays separate from validation. The 22-case source threshold fixture passed. The mixed native fixture now accepts a five-item source and requires new playable posts from both sources in three rounds. Manual Refresh retains its new-generation reset. | Run the three native rounds with busy and stalled sources, confirm selection and both owners’ actual publications, and verify device diagnostics and terminal states. |
| D01–D06 | The first released tap acts immediately; a following double tap on the same player restores the preceding playback intent before liking. Audio deactivation no longer blocks the immediate pause action. Paused-only audio controls and the silent-video indication are preserved. | Real touch-to-transport and touch-to-frame timings on iPhone. Verify double tap, hold, scrub, scroll, interrupted input, reduced motion and photo transitions. |
| E01–E08 | Per-post feedback contributions have durable receipts. Library unlike reconciles prior rank, reset preserves liked items without leaving rank debt, and exact exclusion undo removes its corresponding contribution. New item exclusions include the source. Feedback in Tapes stays local. The explicit Teach website feedback menu opens the exact post for a manual site action. Readback checks the control’s toggle state when available. Explicitly reporting no matching control is remembered for that source and intent and can be reset. | Native durable-write failures, Library interaction cycles, large history, actual supported website controls and interrupted profile cleanup. |
| F01–F12 | Save receipts control input clearing for profiles, preferred tags, playlists and sources. Source undo restores the exact owner’s lesson. Legacy shared rules are available as read-only fallbacks. Browser filters and popup inspection are grouped in the shield and Media inspector. Tapes and Library use native playback. Teach source gives people an explicit route to the website and its troubleshooting tools. Tapes enqueues the full media type with a persistence receipt and preserves an already-paused queue. | Full device endpoint walkthrough, visible focus/return behavior, accessibility and hit geometry, actual completed file and retry/retention. |
| G01–G05 | Portable tests cover old profile and source decoding, direct/gallery paths, source methods, isolated sessions, honest terminal states, Library and diagnostics. The original R6 diff and untracked source were preserved. Build 18’s native fixtures remain historical evidence. | Rerun launch, playback, private-site gates, saved media, download and settings regressions on the intended platforms. |

## Teaching and refill checkpoint

| Case | Expected outcome |
| --- | --- |
| A01, A04, F01 | Open **Teach source** to scan and review examples. Choose **Teach or troubleshoot on site** to demonstrate taps and swipes, inspect streams or hide distracting layers. Returning from the site carries examples and exclusions for that listing into review. **Add this post to Tapes** uses the verified preview and leaves the saved source lesson alone. |
| A02, A03, A06 | Pair a thumbnail with a decoded video from the same source. If a stream has expired, try its known post. Only shared post evidence teaches a relationship for future posts. Exact saved pairs and matching covers on new posts have separate controls in Website Lessons. |
| B02, B06, B08 | A loaded poster, an audio-only stream and an advancing clock are insufficient. Two decoded presentation times are required. Stream recovery can retry the same canonical post once. A failed preview offers retry, another example and explicit troubleshooting. |
| C01, C03, C05 | A green check requires five distinct new decoded videos across three advances. Refresh Tapes resumes the verified detached scanner for the same listing, profile and session when that scanner is still valid. Previously scanned examples stay out. Existing Tapes selection is kept when the source adds verified media. Automatic refill credits the specific attempt that queued a playable arrival. |

The primary project and Xcode 26 adapter set bundle build 19. The IPA script reads the same number for the filename and checks the app and share extension bundle versions against it.

## Source verification

The Linux checkpoint ran 199 Python discovery and runtime unit tests, 37 pinned yt-dlp format and plugin tests, all nine Node suites, and the targeted Foundation and contract scripts. The Swift discovery proof, poster luma, scoped lesson rollback and 22-case refill fixtures passed. The scoped storage fixtures used OpenSSL SHA-256 inside the temporary Linux test source in place of CryptoKit. Production uses CryptoKit. Swift syntax parsing passed for the changed source and assembled native probe sources.

QuickJS’s native suite requires an Apple Silicon Mac with Xcode. The primary iOS Simulator runner stopped at the missing `xcrun` dependency on Linux. Simulator playback, native teaching and correction, the mixed-source refill probe, and physical iPhone cases remain open. The 50 synthetic Shorts transitions verify post identity. Live playback of an authorized Short remains open. The bundled-payload check requires an IPA. The build 13 and 14 historical byte comparisons require their original private source objects, which are absent from this checkout. The UI runner can run candidate cases without the historical comparison or accept the historical source with `--baseline-source`.

Run the source checks from the repository root.

```sh
python3 -m unittest discover -s scripts/python_tests -t .
for test in scripts/test*.cjs; do node "$test" || exit; done
python3 scripts/test_b19_evidence.py
python3 scripts/test_scoped_pair_method.py
python3 scripts/test_refill_threshold.py
python3 scripts/test_teach_feed.py
```

The native checks use `scripts/feed_test/run.py`, `scripts/feed_test/ui16/run.py`, `scripts/feed_test/run_r6_pair_probe.py` and `scripts/feed_test/run_b18_refill_probe.py`. A source test pass does not close an end-to-end case. Native and physical acceptance is open, including the two known Build 18 regressions that motivated this work. The unsigned IPA workflow is active and supports manual dispatch. The candidate is a source checkpoint until the native gate and the Xcode runner prerequisites are verified.
