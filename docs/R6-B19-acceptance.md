# Pricovery R6 build 19 source checkpoint

The comparison base is the public R6 review commit `c1a1d608ec47627d1189ec57736605d5ad453bb6`, tree `9f4c63e6eb35deb26315638fc591c0e1e9141d4a`. Its parent is the reviewed R5 baseline `9f3b95f0956bb99aaf201364c767e1697888b681`. The branch history retains the build 18 implementation and regression fixtures. The pre-reconciliation R6 checkout remains independent. Its 60-example, adaptive-route, artwork and proof fixtures still pass there. The stronger Shorts identity checks are integrated here. The other R6 implementations need separate reconciliation against the build 18 snapshot, queue and source owners.

## Acceptance ledger

The engineering review defines 58 cases across seven families. The table records the source evidence available for each family and the remaining native and physical gates. All P0 cases require actual publication and playback evidence. Portable subchecks do not count as complete end-to-end passes.

| Cases | Source checkpoint evidence | Open acceptance |
| --- | --- | --- |
| A01–A08 | The shared-image fixture failed on build 18 and passes here, retaining the standalone photo and both post IDs. New method, field and playback-option writes use exact canonical listing and profile keys. On-feed correction validates the generation and saves the lesson before replacing the item. On failure it keeps the loaded pair available. | Run Teach and Correct through detached refresh and cold launch. Verify the resulting new-post relation on rotated links, exact configured-source isolation, receipt and undo. An unlike-ID pair still needs evidence of the relationship before it can teach automatic pairing across posts. Legacy layout reads and existing host-level privacy settings remain in use. |
| B01–B10 | The exact build 18 source selected the stale poster ID on transition one. The candidate passes 50 simulated transitions. The extractor contract checks resolved IDs and rejects conflicting or incomplete data. Active native validation also requires a video presentation size. Preview requires two frame presentation times. | Native admission still needs direct decoded-frame evidence for every video route. Test first-frame artwork, wrong transport, broken video, gates, aliases and real authorized Shorts playback on device. |
| C01–C09 | The fifth-last threshold fixture passes. Each low-water trigger records an obligation for all enabled sources, including owners with a job in progress. Progress through distinct examples clears the empty-batch streak. | Run mixed native A5/B6 with a busy owner, a stalled candidate and three refill rounds. Measure validated publications per owner, verify manual reset, and distinguish queued counts from playback. |
| D01–D06 | The surface disables double-tap recognition where the view has no like action, removing an unnecessary wait there. | Ordinary Tapes with double-tap to like still needs touch-to-pause measurement and gesture arbitration. Test hold, drag, scroll, interrupted input, reduced motion and physical photo transitions. |
| E01–E08 | Build 18 rank, Library and manual site control behavior are inherited. | Rank/Library reconciliation, interrupted writes, undo and supported site-action receipts require native evidence. |
| F01–F12 | Build 18 screens and native fixtures are preserved. Lessons displays the scoped listing methods for configured or currently observed pages. | Run endpoints in the native UI suite, verify source and profile settings, actual download delivery, return state, touch geometry, accessibility and diagnostics. |
| G01–G05 | Python suite and all eight Node suites pass. Targeted Swift checks cover legacy reads, source/profile scope, continuation threshold, saved routes, explicit correction and Teach exclusion. | Re-run the inherited app, device and media cases. Verify no unrequested data migration or interaction change on upgrade. |

## Reproducing the source evidence

Run from the repository root. Portable Swift fixture checks use CryptoKit on macOS. This checkpoint also ran the two Foundation-only CryptoKit fixtures on Linux with OpenSSL supplying SHA-256 inside the temporary test programs. The app code was unchanged for that substitution.

```sh
python3 -m unittest discover -s scripts/python_tests -t .
for test in scripts/test*.cjs; do node "$test" || exit; done
python3 scripts/test_scoped_pair_method.py
python3 scripts/test_refill_threshold.py
python3 scripts/test_teach_feed.py
python3 scripts/test_short_routes.py
python3 scripts/test_manual_snapshot_pair.py
python3 scripts/test_snapshot_pair_ui.py
```

Native follow-up uses `scripts/feed_test/run.py`, `scripts/feed_test/ui16/run.py`, `scripts/feed_test/run_r6_pair_probe.py` and `scripts/feed_test/run_b18_refill_probe.py` on macOS. Build 18's reported four native passes are historical evidence. The two unresolved build 18 fixtures and all build 19 native and physical cases remain unverified. The source checkpoint has no IPA or release acceptance.
