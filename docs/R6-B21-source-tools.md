# R6 source tools and Explore checkpoint

This source candidate starts from Build 21, commit `dd31cfc1fdb7b8eaa8afed540ecc770a76b7539e`. No IPA was built. Build 21 remains the rollback checkpoint.

| Journey | Candidate behavior | Verification |
| --- | --- | --- |
| Browse Explore quickly | Ask the shared scheduler for more when 24 tiles remain below the top anchor. Explore scans target 16 candidates and offer a new round when inventory changes or the current round finishes. Loaded-post search keeps its local scope. | Source contract passed. Fast flings, repeated rounds and time to the next row under slow network still need iPhone verification. |
| Teach or troubleshoot an original post | Open Original starts in the in-app site view. Find Streams and the external browser are explicit actions. The source panel groups fetch directions, image visibility, queue and scan status. | Source checks passed. Navigation, queue selection, recovery and return to the same Tapes position still need iPhone verification. |
| Identify a label, site feedback control or temporary hide target | Tap the page or browse candidates with a slider. The current text appears beneath the slider. The outline follows the live element and verifies the page before confirming. The website's feedback control requires a separate user action on the page. | DOM fixtures passed for live outline, stale candidates and passive feedback inspection. VoiceOver, Dynamic Type and target selection in WKWebView still need iPhone verification. |
| Handle a source with unpaired covers | Hide images from source controls, Tapes More, Sources or Queue. The source preference persists and filters image-only posts after thumbnail pairing. Mixed galleries retain their videos. Multiple fetch directions can run within one source, with bounded horizontal attempts in each batch. | Source checks passed. Mixed gallery conversion, cold-launch persistence, undo and combined vertical and horizontal navigation still need iPhone verification. |
| Play and share a mobile Short | Give yt-dlp the exact post and try the same ID through the public desktop watch route when appropriate. Keep playback native. Sharing prefers a stable post, can use a public direct link, and labels a source-only fallback. | Shorts DOM transitions passed. The Swift route fixture and actual yt-dlp and AVFoundation playback, platform sharing and playback controls still need native verification. |

This checkpoint is source-only. Linux checks passed 211 Python tests and 10 Node suites. The Swift syntax scan reported the same four grammar limitations on the baseline and candidate. Xcode compilation and native UX acceptance remain open.

## End-of-feed fallback

The baseline is `f11cf6a`. The fallback uses the current profile's enabled sources and the existing per-source refill scheduler.

| Case | Expected behavior | Gate |
| --- | --- | --- |
| Tail-1 | Exposing any of the last four Explore tiles or selecting either of the last two Tapes posts queues idle sources. Backscroll and switching between Explore and Tapes on the same tail do not schedule it again. | Source and native scroll |
| Tail-2 | A busy or queued source is covered by its existing work. Other enabled sources can still be queued. A no-growth tail cannot cause an endless series of fallback scans. | Scheduler |
| Tail-3 | Results go through normal admission and append after existing posts. A current post, Explore scroll anchor and earlier items stay in place. Sources still use their retained cursor or playlist offset where available. | Source and native scroll |
| Tail-4 | Loaded-post search, Library playback, paused continuous refill and disabled sources do not trigger this fallback. | Source and native scroll |
| Like-1 | The heart and photo or video double-tap route through the same feedback action. The first successful like can teach an exact post. Later likes update the local rank and attempt the verified website control once. Repeated double-tap leaves a liked item liked. | Source, synthetic DOM and native gestures |
| Shadow-1 | Open Original, site feedback and the existing label and teaching tools can borrow a retained same-source page after exact media matching. A borrowed page keeps its DOM. A dormant page suspends media while the scanner is idle. | Source and iPhone lifecycle |
| Shadow-2 | An exact post can use one serialized temporary page when live state is unavailable. The click requires the saved button identity, one matching control, explicit toggle state and the original post or live media in the same card. An already selected button is never clicked. Older selector-only lessons need to be confirmed again. | Source, synthetic DOM, live session and WebKit |
| Shadow-3 | If the site has discarded the exact live element or the learned control cannot be verified, keep the local Like and show the result. Account changes cancel outstanding work. | Source and native lifecycle |

The source and synthetic DOM checks are portable. Real website toggle persistence, virtualized feeds, takeover and return on iOS, the physical last-four and last-two scroll thresholds, and memory and frame timing still need device verification.

## Single-page shadow routing

Baseline `682e4cd` retains up to six feed cursors. The candidate must prove a direct URL with native playback before skipping the shadow. A single shared lease serializes background WebKit work. Existing profile-owned site rules and append-only refill remain authoritative.

| Case | Expected behavior | Gate |
| --- | --- | --- |
| Route-1 | Exact, independently resolved tapes take the direct route after native validation. Unverified, reused, or browser-resolved posts use shadow routing. | Source and Swift fixture |
| Route-2 | Seven sources can retain separate checkpoints with at most one background shadow page. Rapid selection, profile switches and borrowing a page for teaching cannot publish stale metadata. | Source, DOM and device |
| Route-3 | Find the current tape by unique media or verified post identity. Duplicate and adjacent cards cannot change its title, thumbnail or website feedback target. | DOM and device |
| Route-4 | Background playback stays suspended. Early and tail refills append through existing admission in both modes. A lost virtualized post reports that limitation. | Source and device |

## Threads video

The bundled yt-dlp 2026.8.19 recognizes example post URLs on both official Threads domains only through GenericIE. The app now registers a scoped handler before GenericIE for both the original Palladium download pipeline and Pricovery's discovery and playback pipeline. It accepts a video published for the exact post and refuses redirects to a different post, unrelated replies, unsupported hosts and ambiguous multi-video posts. Tests use synthetic public markup and the real pinned downloader with network requests stubbed. Live Threads markup, iPhone playback and IPA staging still need a device or built artifact.

The combined source candidate passes the standard Python suite and all ten Node suites. The Threads fixture also passes with the pinned yt-dlp wheel loaded separately. Adding that wheel to the entire Python suite reproduces the baseline package-cleanup fixture failure because the wheel remains importable on the host. The Swift syntax scan matches the baseline's four grammar reports. Native Swift compilation, seven-source memory and scroll timing, and real Threads playback remain open.
