# Pricovery B27 — Closed-loop teaching and interaction consolidation

**Decision document for Ephraim · 30 December 2026**

**Status:** plan approved; integrated candidate prepared for hosted native verification. Physical iPhone acceptance remains pending. B26 is the current delivered app (native archive source `e79aa18`, R6 test-only follow-up `0d040b7`). Two six-worker review passes inspected the exact B26 source. User-device feedback confirms that title discovery works in at least one source, but the result does not replace the Tapes title. The other findings below distinguish source-level evidence and executable host checks from physical iPhone acceptance.

## 1. Product outcome, not a feature checklist

A person with no programming knowledge can turn a website into a reusable, profile-scoped Tapes source, see **the correct media and metadata in the real feed**, and keep swiping until the website actually runs out of content. Teaching is not complete because an element was selected, a selector was stored, a preview succeeded, or a request was queued.

```
Add source → Open site → Teach / detect → Test 3 fresh posts
       ↑                           ↓             ↓
       └──────── Correct and retest ──────── Match all three
                                      ↓
                       Verify fresh automatic continuation
                                      ↓
                        Commit scoped lesson atomically
                                      ↓
                    Apply to real Tapes + verify result
                                      ↓
                 Swipe → replenish → swipe → replenish …
                                      ↓
                      Reload / reopen → same learned method
```

A website may be finite, unavailable or protected. No app can guarantee an external site supplies infinite media. **Guarantee the deterministic behavior of Pricovery's own loop:** every state reaches an explicit outcome, retries are bounded, old working learning is preserved, and the next possible action is always visible. No misleading “successful” state when actual publishing has not happened.

## 2. Teaching: one workspace, one learning model

### Proposed interface

One source-specific workspace, not repeated popups. Use a compact segmented control:

| Teach | Test | Tools |
|---|---|---|
| Original page, choose/label the media and movement | Fresh fetched posts; current values, match/correct and apply | Inspect, source diagnostics, privacy/session, temporary hide, advanced rules |

- **Teach** automatically identifies what it can. A regular user sees “Video”, “Thumbnail”, “Title”, “Description”, “Ad”, “Next posts”, “Related posts”, not DOM terminology. Tap or type visible text; actual fetched text is shown before confirming. Advanced selectors remain available in Tools.
- Use the existing two-column pairing picker: image with decoded preview, video with actual first frame/playable preview, explicit Add Pair; each side can have a different URL. Never force equality of URLs. Bind the pair using post identity/structure and confirmed evidence.
- Distinguish same-post thumbnail from a genuine photo or gallery. Preserve images unless confirmed to be duplicated covers or ads. If source legitimately has no title/description/thumbnail, explicitly mark that field absent; never replace it with a previous post's value.
- Teach movement roles separately: primary continuation vs optional related branch, in the directions the user actually chooses. Do not assign arbitrary meaning to right/left and do not break existing single-direction feeds.
- Keep existing visual picker, tap/swipe demonstration, search text, direct media inspection and full-post links. They are alternative ways to teach the same draft, not separate save pipelines.

### Test fresh fetch — the missing link

**Test fresh fetch** uses the exact candidate method through the real Tapes scanner, not a different UI-only scraper. Capture the first three distinct **raw** posts it returns, including wrong thumbnails, images or unsuccessful streams. Do not cherry-pick only successful results.

Each example displays:
- Post identity and source (human-friendly), playable media or honest failure reason, thumbnail, actual title, description (or absent).
- A match action for each relevant field and a clear per-post Match / Correct decision.
- Correct opens the relevant existing selection/pairing step in the same workspace; returning preserves the three samples and prior selections.
- Any change to the candidate rule invalidates the old verification. Retest on new distinct samples. Repeated copies of the same video/stream/post cannot count as new examples.
- If only one or two posts exist, do not claim a reusable infinite-refill lesson. Make the limited outcome explicit and allow adding a verified individual post.

### Apply and permanent proof

1. An **exact current-post correction** may update that post immediately after its real identity and value match. B26 title preview succeeding but not propagating is a gap: Done must explicitly update the correct current/queued Tapes record, preserving media ID, playhead and other sources. If no exact match, state why and offer Test/Refresh, not a generic Done success.
2. **Reusable learning** requires three independently observed posts demonstrating the proposed structural rule, then actual playback validation of at least five distinct unseen videos across at least three observed automatic loads where the source provides them. Test every taught primary movement. No invented playback, assumed negative-control result or unverified distinct-listing/detail bypass.
3. Before commit, bind the proof to the exact profile, canonical source/listing and route, session permissions, draft fields/media rules, revision and sample identities. Source or rule change makes it stale. Keep the prior verified lesson active until the new proof succeeds. A user correction to one post is not proof of an entire source.
4. Commit rules, source configuration, verification receipt and relevant role mappings atomically; invalidate only the affected source's obsolete scanner and cache. Use the existing lesson persistence transaction, not parallel stores.
5. Apply to **actual Tapes**. Verify the admitted item belongs to the correct source, has the correct displayed title and playable media, and no separate duplicate thumbnail. Select/locate the verified post visibly. If applying fails, do not report “Website taught”; distinguish saved draft, verified method and actual publication. Preserve old feed on failure. Continue refill and verify cold relaunch.
6. Website Like/Not interested are optional. Local like/rank/exclusion succeeds regardless of website controls, cancellation, offline or expiration. Optional site teaching must positively verify the exact control and post before saving an automatic positive-action mapping; never automatically send a negative action. Remember an explicitly confirmed “No such button for this source” per intent, with a way to retry; a scan failure is not proof of absence.

### B26 source findings behind these changes

| Evidence | Change |
|---|---|
| `saveLabel` ~16051 stores candidate after one live check; `invalidateTeachingMetadata` ~3589 clears warm cache only. | Separate exact-post correction, staged reusable rule and feed publication; re-read actual Tapes item. |
| `approve` ~17037 stages only non-distinct routes; linked/detail can bypass holdout and testedRules can lack draft. | Same exact draft/receipt gate for all source-wide paths, including listing+detail. |
| `checkContinuation` ~17215 and native ~14700 literally construct `negativeControlsPassed:true`; direction proof can survive excluded sample removal. | Evidence-driven positive/negative proof; compute surviving distinct and movement identities, test duplicate/foreign/unsafe rejection; absence of genuine negative example is disclosed. |
| `startBrowserFeed` ~6934–6960 may save and announce “Website taught” before Tapes install, even on failure. It discards clips without consistently clearing stable IDs. | Preflight, scoped atomic apply, actual admission/decoded playback outcome, consistent dedup identities; rollback or honest partial state. |
| `recordVerifiedThumbnailGroup` ~2222 and `recordCard` use two subjects; repeated manual pair confirmations aren't distinct posts. | Three unique examples for new broad rule, immediate exact correction remains separate. |
| `interest` ~9130 delays local exclusion until optional popup presentation; `No such button` ~8759 does not record explicit opt-out; legacy auto-Like signatures aren't verified. | Local action is unconditional; optional remote action is exact-post, verified and separately reported. |
| `openOriginal` ~6399 tries expensive alignment even when exact URL is already known. | Direct verified post link; cheap retained-page check; immediate source fallback; explicit cancellable “Locate this post” only if requested. |

## 3. Interaction hierarchy — reduce both options and taps

**Core rule:** reduce visual noise without burying frequent actions behind many click layers. No duplicate state or parallel destinations. Primary user task takes precedence over technical detail.

### Tapes (normal operation)

- **Top-left:** quick profile switch, Profiles, Queue. Standard pull-down at first/top post refreshes. Accessibility/keyboard equivalent and explicit retry in empty/error state; don't force hidden gestures.
- **Top-right:** globe opens original post/source immediately. No source diagnostics panel before the website.
- **Visible action bar:** Like, Not interested, bookmark, relevant share, play/pause, minimal sound + progress controls. Feedback results distinguish local vs optional website action. Local defaults never require a website popup.
- **Bottom-right …:** only contextual actions below. Do not repeat Queue or feedback.

| B26 bottom-right menu | Proposed destination |
|---|---|
| Queue | Remove duplicate; top-left owns normal queue |
| Suggest less | Remove duplicate of visible thumbs-down; topic preferences remains distinct |
| This is an ad / This is a thumbnail / This is a photo / Teach full links / Teach an ad layer | **Correct media** → Teach workspace preselected relevant source/current post, direct role tabs |
| Hide this thumbnail | Only proven cover; genuine photo can use exact Hide item (not false thumbnail label) |
| Download media | Keep |
| Topic preferences | Profiles → Interests; contextual shortcut may deep-link here, no new popup |
| Source controls | Profiles → Sources, current website expanded; same route, no standalone source window |
| Hide images for this source | Contextual only when an image is displayed; source setting is reversible |

For saved media contextual tapes, B26 ellipsis contains only Download; replace unnecessary extra tap with direct download affordance. Preserve actual sharing, bookmark and fullscreen behaviors that apply.

### Profiles — one sheet, no management chain

**Sources | Interests | Profile** segmented control. Sources is default. No standalone Sources popup, no Profiles → Manage Sources → Source Settings chain.

- Sources: visible name/path and enabled toggle. Add website in the same view. Direct Teach button; optional Add without teaching. One inline expand reveals URL edit, primary/related directions, session opt-in, image visibility, website feedback mapping, retry, original, scoped diagnostics and lesson details. Swipe delete + undo; reorder without leaving screen. Only affected source changes.
- Interests: preferred/learned/avoided topics, reset/remove, exclusions and local feedback settings. Move duplicated preferences here.
- Profile: switch/create/rename (where supported), default startup, delete with confirmation/private cleanup. Selecting profile changes context deliberately. Stale source actions are discarded.

Click budget from Tapes: top-left → Profiles = 2 taps, sources already visible. Teach / expand source controls = 3 taps total. Switching segment = 1 tap. No redundant manage button. At large accessibility text sizes use an accessible equivalent without truncating or concealing the meaning.

### Explore / Gallery

- Home of search; call it **Search loaded posts** unless real remote search exists. Clearing search is one tap. Respect selected query/filter and scroll anchor.
- 2-column grid; tap item opens Tapes with recorded Explore origin. Swipe left edge/back must return to the exact Explore grid position and search, not Library.
- Pull down at the top to refresh: call the same authorized feed refresh generation, preserve selected search and old grid while new data arrives; gallery/Explore refresh never silently resets profiles or deletes user data. Show retry/empty/no results/prompt/exhausted states separately.
- Force-fetch uses the same multi-source refill policy, not a fixed three-post limit.

### Library / Downloads / Settings

- Collections and Downloads remain distinct. Profile in collections is clear; local downloads shared across profiles should not pretend to be profile-specific.
- Liked, Bookmarked, History, Playlists consistent native grid/list and context menu; history becomes tappable to replay (or explicitly read-only by user choice); swipe removal/undo subject to existing contracts. Saved-media Tapes preserves exact return scroll and profile. Empty states say which collection is empty and one correct next action.
- Playback queue ≠ download-job queue. Keep download pause/resume/retry/delete, format chooser and history, but avoid duplicated options on a single item. Expose icon label Paste/Clear link.
- Settings holds global playback/quality/accessibility/storage/filter defaults, Console and technical maintenance; website-specific lesson management belongs in Profiles Sources. Settings search maps specific terms to the correct actual destination.
- Preserve existing correct native gestures, playback, download and library functionality. Consolidation is not permission to delete features.

### Original website / teaching child screens

One browser presentation and one typed child route. Top Close/back semantics distinguish leaving website from returning to previous website page (web back disabled when no history). Tools includes Reload, Open in Safari, temporary hide versus permanent ad rule, Undo/reset with exact scope. Teach/Test tabs own Find, Label, Pair, Review, Verify, Apply. Remove repeated Find streams and Label this layout entries across top shield, bottom toolbar and inspector. No stacked modal with unrelated ownership. In browser, output values and the next decision come before raw DOM/debug details. Expand debug only if needed.

## 4. Standard gestures, latency and source isolation

| B26 observed risk | Proposed behavior / measurable acceptance |
|---|---|
| `pager` 9532 already has .refreshable, but empty view lacks it. Manual `refresh` 6486 clears pages immediately; removes the pager/indicator and cache fallback. `refreshFromTop` ignores some busy cases and awaits whole task. | One asynchronous refresh owner for top of actual feed and Explore gallery; acknowledge gesture ≤100ms target, only commit first fresh playable generation when ready. Keep old content/loading indicator until then; offline retains usable old data, no stale-new claims. Page 2+ down means previous page, not refresh. Pull at top once; cancellation/short pull zero. |
| Explore `openExploreTapes` 358 vs `returnFromTapes` 354 always Library. | Typed route origin, exact return anchor/filter, native back gesture preserves context; fallback Library only without origin. |
| Parent drag classifies edge/other then final vector may trigger horizontal gallery using newly selected clip (9254–9304). | One owner per gesture: modal/expanded description or scrub → edge-back → pinch/hold → vertical pager → horizontal gallery. Axis lock once, capture original media ID. Up/down cannot change a horizontal child; back cancel restores same frame/position. |
| Source add/edit/enable/remove/session call global reset; modal dismiss triggers another global refresh (3114, 5201, 5215, 5239, 4871). | Per-owner generation/cursor/queue invalidation. Other sources, selected media and playhead remain unchanged. Global refresh only from explicit user action/profile switch. Session consent continues same teaching workspace. |
| Independent profile/Source/Browser/Pair/Interest/Inspector sheets can overlap; dismiss callback directly plays and consumes stale intent (9678–9732). | One typed presentation session with source/profile/post/generation and explicit result. Exactly one handoff after modal closes, no user-pause override. Pause reasons are independent: app background, modal, user, engine, scrub. Resume only if all cleared and user intended play. |
| Initial goal counts queued candidates, not playable; 12 unvalidated items can block more discovery while zero playable (4436–4468, 4498). Host reproduction confirms. | Separate admission vs validation vs actual ready-to-play/resident. Release first valid item immediately, background target 10–15, bounded parallel validation/refill. Do not wait for all sources; failure reason and safe retry. |
| Tail refill token consumed globally; busy source can miss same tail forever (1836, 4590), host reproduction confirmed. | Per-source refill round. Re-arm eligible idle source exactly once per anchor/round, never infinite spin on confirmed terminal. Load ahead of tail/threshold, mixed sources independent. |
| Like branch suspends other refill, only late results lack enabled gate (4515, 5333, 7203). | Same exact liked source/post + explicit taught direction, bounded asynchronous related job. Other sources continue. Verify media then prioritize new branch after current item; old queue retained as fallback. Cancel on unlike/profile change/pause. |
| Warm cache stores metadata only; historical validated IDs can overcount actual resident playable media (3600, 5501). | Cache last 3 unseen authorized media candidates per source; clearly distinguish metadata/previews/playable bytes. Revalidate expired streams; no promise of offline playback absent actual data. |
| Unknown owner defaults enabled, stale removals/edits can leak into admission; global stable key can hide ownership. | Reject unknown/disabled/stale source in every admission, source/profile/revision binding; global display dedup cannot count another source's item as verified lesson. |
| Debug toast repeated per event and resets timer; counts before admission; missing exact branch states (3803+). | Coalesced source diagnostics: idle/scanning/validating/ready, actual movement, admitted vs resident, dedup/exclusion, terminal reason, source/related branch status. Debug toggle in Advanced, history accessible inline by source. No raw private URLs in export by default. |

### Accessibility and native fit

- Use standard [Apple refresh controls](https://developer.apple.com/documentation/uikit/uirefreshcontrol), [SwiftUI refresh actions](https://developer.apple.com/documentation/swiftui/refreshaction), [segmented controls](https://developer.apple.com/design/human-interface-guidelines/segmented-controls), [gestures](https://developer.apple.com/design/human-interface-guidelines/gestures), [menus](https://developer.apple.com/design/human-interface-guidelines/menus), and [layout](https://developer.apple.com/design/human-interface-guidelines/layout) where the existing architecture permits. Preserve native swipe/navigation conventions, gesture alternatives, and 44pt hit targets.
- Landscape currently loses much of normal Tapes chrome (9525, 9579, 9604–05). Show safe, reachable controls on tap, same playback position, no accidental pause/exit. Rotation retains selection.
- Long-press website feedback and gallery/pinch/speed actions need visible or VoiceOver alternatives. “Identify website control” must be discoverable without hidden gesture. Gallery next/previous named AX actions. Teaching visual picker needs browsable elements by name, not only coordinate drag.
- Test Dynamic Type maximum, small screen, keyboard, portrait/landscape: sticky controls/wkWebView boundaries remain reachable, no focus trap; use scrollable/adaptive panels, not artificially tiny fonts. Restore accessibility focus to initiating control or new post after transition. Respect Reduce Motion.

## 5. Adversarial journeys and release acceptance

**Attack the complete loop, not individual buttons.** Test source structure, human interpretation and lifecycle together. Cases below are test design/read-only source walkthrough; they do not represent six real human participants or a successful device test.

| Persona / challenge | Demonstrate deterministic end |
|---|---|
| First-time phone owner, doesn't know DOM or stream | Add known website from Sources; one plain-language “Teach” entry; first 3 actual output samples show playable media, cover and title. User can correct by tapping visible text/preview. Optional fields skipped explicitly. Confirm arrives in real Tapes; pull down gallery/top and reopen app, method still active. |
| Ordinary reels user, impatient fast swipes and likes | Current item remains stable; correct wrong thumbnail/title from …; return to same source/position; Like optionally prioritizes taught branch, no accidental deletion; near tail auto-preloads, back from Explore restores filter and grid. Source A slow must not prevent B filling. |
| Technical user, virtualized three-slot shared player | Active slot changes 1→2→3→1, exact post/title recomputed not absolute index. Ambiguous multiple visible titles and conflicting post IDs stay unbound; one visible title with no linked media says partial, not success. |
| Listing/detail split, two sources same domain, mixed direction | Teach listing progression plus post detail fields, retain different source roles, no unchecked direct commit for detail. Related direction explicitly selected. Same media URL across sources can't become false lesson proof. |
| Limited data / expired or blocked site | Explicit timeout, stop/retry, sign-in consent, no auto-dismiss gate; same source draft retained. Existing feed available, optional no controls fallback, no uncontrolled site action. Reopen after restored connectivity resumes correct generation. |
| Accessibility user, small device or landscape | All essential steps reachable with VoiceOver and without hidden gestures, exact label/pair selection alternative, focus restored, max text size, rotation retains playing/post state. |

**Release gates, all on the same candidate:**
1. **Three fresh posts:** first raw captured results include errors, no cherry picking; actual role values, video/image proof; duplicates/aliases cannot increment sample count.
2. **Wrong choice:** mismatched thumbnail, title from adjacent slot, stale source, cancellation all refuse broad save, prior active rules and other-source feed unchanged.
3. **Continuation:** five unique unseen actual playable posts in at least three advances where available; no duplicate/demonstration/foreign/ad/preview admission; no fabricated “negative controls passed.” Terminal reasons explicit.
4. **Tapes:** actual current post and three distinct proof examples show matching title/video/cover; playback resolves; duplicate image cover not standalone; real photos preserved. Confirmed metadata persists during refresh and new refill.
5. **Permanent:** reload, cold app relaunch, switch away/back, same-source cursor reopens and loads three further batches using verified lesson. Other profile and same-host unrelated source unchanged.
6. **Optional feedback:** no such button, already selected, wrong page, cancel, network error → local action done once; remote mutation only with verified exact intent and post.
7. **Gestures:** first/top pull exactly once, shortened/cancelled pull zero, page 2 down goes previous, Explore/gallery top refresh preserves filter, nested expanded caption and scrub do not refresh, edge-back cancels without page/child change.
8. **State/persistence:** rapid duplicate taps, profile/source change during scanner, permission edit, engine/background/modal dismissal; correct route and pause state; no obsolete writes, double release or lost teaching draft.
9. **Responsiveness:** measure input feedback p50/p95, first verified frame, 10–15 playable target, resident inventory vs queued, starvation and debug-on/off frame performance. Report baseline and actual improvement; do not claim 100× or instant feed without results.
10. **Regression:** preserve existing direct video/YouTube, working horizontal-only source, image GIF/gallery, profile deletion, Library playlists/history, download formats/queue and source edit controls. Verify host tests and simulator; exact physical iPhone acceptance remains required.

## 6. Implementation order and decision

One combined B27 candidate, not a chain of premature IPAs:
1. State owners, scoped lesson transaction, permanent metadata propagation and source-specific refill correction.
2. Shared teach/test workspace, three-post evidence, exact pairing and post-publication gate.
3. Profiles segmented tabs, contextual menu consolidation, pull-refresh, original link and origin/back/gesture fixes.
4. Optional feedback local-first, explicit related directions, diagnostics and accessibility.
5. Regression/host tests, simulator/native compile, package, then exact phone acceptance. If GitHub macOS runner is unavailable, report queue status rather than claiming release.

Draft patches from the initial research may be reused after approval, but must be reconciled with this revised plan; no draft implementation alone constitutes completion. Review as one coherent end-to-end change. User approval required before landing or building the combined patch.


## Integrated host evidence and remaining release gates

The adversarial walkthrough included inexperienced users, users changing profiles during scanning, and expert users teaching recycled DOM slots. Key failure paths: delayed DOM updates, identical selectors on different cards, same-host distinct listing queries, expired sessions, reused thumbnail resources, and unrelated source state lost during correction. Refresh and stale asynchronous completion are guarded by exact source and profile; receipt checks require three distinct raw examples and five distinct playable items across three movements, including exclusion control evidence.

Host verification on the integrated candidate: Swift frontend parse; 229 Python tests passed / 1 skipped; 12 JavaScript suites passed; actual extracted Swift fixtures passed for metadata ownership, fresh-capture and continuation proof (21 assertions), source mutation, refill receipts, related directions, context navigation, optional feedback, and publication reservations. The CryptoKit fixture needs the native Apple toolchain. Source-level checks are not device results. The actual hosted simulator and IPA packaging must pass before calling this release built. Physical iPhone tests of the owner's dynamic source, source-restart continuation and UI navigation remain necessary and are not claimed.
