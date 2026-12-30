# R6 regression audit

Baseline `1d7d16c` includes the shared shadow and Threads changes. The hybrid contract comes from `3da31ed`. Swift, SwiftUI, WebKit and AVPlayer remain the production implementation. Blood 0.0.26 runs only as a host test and consumes observations emitted by the production Swift policy types.

## Source history

GitHub has no Actions runs for the R6 branch. Build metadata and source are available for Builds 18–21. Exact Builds 12–17 and their IPA artifacts were unavailable in this checkout and remote refs, so the review covers the ten newest available R6 source checkpoints and the earlier Builds 18 and 11 R5. Source snapshots and build numbers are distinct.

The modern Shorts transition, card correction and continuation fixtures were replayed on each listed source. A historical fixture failure can reflect a feature that had not been added yet.

| Source | Change examined | Shorts | Card correction | Continuation |
| --- | --- | --- | --- | --- |
| `1d7d16c` | One shadow, exact Threads URLs, checkpoint recovery | Pass | Pass | 24 checks passed |
| `682e4cd` | End-of-feed fallback, website Like and page borrowing | Pass | Pass | 18 common checks passed |
| `f11cf6a` | Source tools, early Explore refill and mobile Shorts retry | Pass | Pass | 18 common checks passed |
| `dd31cfc` | Build 21 metadata | Pass | Pass | 18 common checks passed |
| `45c2e3c` | Shared Explore/Tapes inventory and text-based thumbnail pairing | Pass | Pass | 18 common checks passed |
| `63e552d` | Native YouTube playback | Pass | Position-independent pairing passed. Later text pairing absent. | 18 common checks passed |
| `585d898` | Build 20 photo and thumbnail correction | Pass | Position-independent pairing passed. Later text pairing absent. | 18 common checks passed |
| `13abd01` | Main-actor teaching continuation guards | Pass | Later card fixture failed | 18 common checks passed |
| `9a22d6b` | Build 19 IPA version extraction | Pass | Later card fixture failed | 18 common checks passed |
| `e0063f5` | Build 19 teaching and refill checkpoint | Pass | Later card fixture failed | 18 common checks passed |
| `c1a1d60` | Build 18 source import | Reproduced stale first Shorts poster | Later card fixture failed | 18 common checks passed |
| `337a7d0` | Build 11 R5 source | Current Shorts fixture failed | Current card fixture failed | 18 common checks passed |

The six latest continuation checks cover checkpoint restoration and exact shadow matching. They are absent from earlier snapshots. Existing Build 11 R4 Actions records show the Simulator playback step failed and packaging was skipped. Build 11 R5's playback job was canceled and packaging was skipped. Those runs were only inspected.

## Patches and regression evidence

| Case | Baseline and candidate |
| --- | --- |
| Selection lifetime | The earlier Open Original guard accepted the same tape ID after a refresh. Capture profile, feed generation, resource URL and selection revision before the asynchronous operation and check them before presentation. The revision covers swiping away and returning and changing children within a gallery ID. The same scope protects deferred website teaching. |
| Shadow ownership | Replace separate waiter and lease state with one typed slot. An outstanding lease or borrowed page blocks claims, only the lease holder can release, explicit requests are FIFO, and queued sources remain eligible after cancellation. Seven-source Swift observations feed the Blood contract. |
| IPA integrity | The previous verifier accepted a synthetic artifact with stale `threads.py` and ran discovery functions read from the checkout. The new verifier rejects that artifact, byte-checks all staged Python modules and the manifests, and executes the packaged discovery and Threads code offline with the bundled yt-dlp. Synthetic archive, no real IPA. |
| Refill fixture and CI | The dormant Swift fixture accidentally left both owners queued before testing the one-queued-owner case. Fix the fixture and run it in the existing verification job. Wire in the other Node suites, real pinned Threads tests, Swift navigation and feedback contracts, and the ownership fixture. R6 push remains outside the workflow's branch trigger. |
| Native navigation | Apply the same accessibility-aware Liquid Glass treatment to custom floating profile, source and search controls. Keep standard system toolbars native, use solid chrome with Reduce Transparency, and retain the bottom-right action bar and readable foreground colors. Open Original shows progress while locating the matching tape. |
| Required reasons | Add the app privacy manifest for local preferences, elapsed-time measurements, and internal and explicitly user-selected file metadata. This records observed native API uses. A complete bundled SDK privacy report and App Store validation remain separate artifact gates. |

## Blood contract and remaining gates

The host oracle independently checks three contracts from the real Swift observations: exact tape and profile scope, single shadow ownership across seven sources, and refill coalescing with append-only eligibility. Deliberately changing the recorded stale-generation result, overlapping claim, or append-only source count causes its individual Blood contract to fail. The combined host command took about 7.4 seconds in one run, including Swift observation capture and all three mutation runs. It adds no app target or runtime dependency. No comparison of app performance, memory or IPA size was possible without a native artifact.

Thumbnail matching, same-source teaching, navigation, cache and persistence retain their Swift, JavaScript and packaging gates. Coverage of the full WebKit DOM, AVFoundation, visual contrast and hit targets, VoiceOver, Dynamic Type, Reduce Motion and Transparency, live website feedback and Shorts, cache upgrade and rollback, and native seven-source performance remains open. The old cache byte-comparison fixture references a missing private baseline. The scoped pairing fixture requires Apple CryptoKit. Neither was counted as passing. Hosted macOS availability was not demonstrated and no macOS workflow was started.

Final host checks ran 227 Python cases with one dependency-based skip. The skipped yt-dlp integration ran successfully in the separate six-case pinned-wheel suite. Ten Node suites and eight portable Swift fixtures passed with Swift 6.2.4. The real Swift frontend parsed the app source. A source-shaped archive containing the pinned yt-dlp wheel passed the expanded IPA verifier, while its copy with a stale Threads module failed. The prior verifier accepted the same stale copy. No iOS app was compiled or installed.

## Deliberate-break pass after `d68532b`

- Interrupting a tail refill after it started consumed the source’s request. Returning to the same tail could silently lose the refill or restart it without append-only mode. The in-flight job now carries its request and returns it to the queue on suspension, with an epoch check preventing restoration after reset. The Swift fixture interrupts each of seven sources and checks repeat cancellation, ordinary mode, duplicate tails, and reset. The Blood contract checks the resulting mode and rejects a deliberately lost tail flag.
- A scalar Threads thumbnail field previously raised an exception before a valid video could be returned. The parser now ignores malformed optional cover metadata. An independent conflict fixture showed that a post with two structured videos could still return a single Open Graph URL. Structured ambiguity now stops fallback. Conflicting canonical declarations also stop extraction.
- All replayed cases use production Swift policy or synthetic local Threads markup. There is no live media transfer or native device claim in this pass.

Host results for this pass include 117 Swift refill assertions, nine portable Swift fixtures, 230 Python cases with one dependency-based skip covered by the separate pinned suite, ten Node suites, and 1,500 deterministic Threads metadata combinations. Blood rejected all four deliberate observation mutations, including a lost append-only flag on resume. The synthetic package passed the offline artifact verifier with the patched extractor.
