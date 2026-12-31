# Pricovery B31 — movement failure investigation and acceptance contract

**Release blocked.** The owner reports an iPhone failure on B31. The exact source and native test runtime are unavailable in this workspace. This is a pre-implementation report. No B31 root cause, fix, new build, timing result or passing native check is claimed.

**Branch scope.** This documentation branch starts at the published B28 commit. It contains the investigation and fixture measurements only. The B30 files cited below are not in this branch.

## The primary journey is to finish teaching

Open **Source Controls → Teach**. Show the real site with one next action above the fold. After playback, **Use This Stream** opens **Pair Thumbnail** with **Skip** available. Next, record how to move, replay it visibly on a new post (A), add optional labels, check another unseen batch (B), and test everything together on different posts (C). Show the independent automatic loading result, review the actual examples and **Apply to Source**. The user can finish this entire journey without ever seeing a trial prompt.

If the reel stays still, keep the page and proof in place. Show **Teach Movement Again** as the primary action. If the post changed but no playable media appeared, offer **Play This Video**. If a site requires a real swipe, let the user demonstrate again, record an alternative or return later. A manual demonstration cannot certify automatic loading.

### What the user can return to

* After each accepted change, save a private draft under the active profile and canonical listing, including sources still being set up. Store the last completed step, next action, example references, chosen stream method, pair and skip decisions, ordered movement alternatives, labels, exclusions, corrections, validated results and outstanding checks. Keep incomplete work and fully reviewed work awaiting Apply. Never store session secrets, signed media links or an assertion that the old player is still live.
* Show **Draft saved** only after successful storage. On failure, keep the editor and changes available with **Retry Save**. Back and Close preserve accepted progress without applying it. Discard requires explicit confirmation. Canceling an editor removes only its pending edit.
* **Sources → [source] → Continue Teaching** opens the unfinished step after closing, switching back to this profile or restarting the app. A source in setup remains listed even before its first successful fetch. Show a short summary such as “Stream selected · 2 pairs saved · Next: test movement” with **Review Examples** for corrections. A fully checked draft opens at **Review & Apply**. From a trial in Tapes or Explore, **Source Controls → Continue Teaching** leads to the same draft.
* Reopen with a fresh operation and revalidate the session and current post. If the page or stream expired, preserve earlier choices and request only the necessary recheck. Keep the last saved rule version active until explicit Apply. A stale operation or a changed profile must never publish a draft.

### Three separate user intentions

| Action | Meaning | Visible outcome |
|---|---|---|
| Continue Teaching | Primary action on an unfinished source. The guided screen names the specific next step. | Resume exactly where progress stopped, with useful earlier work intact. |
| Add & Try | Optional secondary action once playback is established. Try the source using the current lesson across posts. | Tapes and Explore share the provisional results and a **Teaching incomplete** status. Offer **Continue Teaching**. |
| Add Post | Explicit manual action for an individual item outside the teaching path. | Save the requested item. No source trial or teaching progress is implied. |

**Example.** A user has selected a stream, paired two thumbnails and taught a title rule. Automatic swiping still fails. On reopening, the next task is to retry movement. If they choose Add & Try, the app uses those stream, pairing and title rules on eligible posts from that source. It can show several fresh results even though continued loading is unproven. If none are available, explain the failure and return to the same step. Never substitute a scanned example, force a trial to proceed, or label the source verified.

## 1. Baseline and evidence boundary

| Evidence | Observation | Implication |
|---|---|---|
| Requested B31 | `935e5f2f42e6c1af579f4130fa059919ed1f6de7`, `local/pricovery-b31`, `/tmp/pricovery-b31/src` | Directory absent. Shared object database cannot resolve the commit. No accessible copy of the exact source found. |
| GitHub Diddian/Pricovery | Commit lookup returned 422. Fetch by full hash returned “not our ref”. The advertised R6 branch resolves to `2288161e25b92bbcf6e4648791d9f14c28484a6e` | B28 is historical evidence only. A GitHub search for the full hash also returned no match. |
| Latest local B30 | `7de6fe366916334105f1eda4db8f418c5715e1a2` | Shares B28 history. Its relationship to B31 is unknown. All existing worktrees left intact. |
| Host | Linux x86_64, no Xcode, xcrun or connected iPhone | A browser-based SwiftUI preview cannot exercise the native integration. |
| Prior checks | Owner reports 88 focused host checks and successful packaging | No raw B31 logs inspected. None count toward the native gate. |

### Recovery procedure

On the computer holding B31, check `git -C /tmp/pricovery-b31/src status --short --branch` and `git -C /tmp/pricovery-b31/src rev-parse local/pricovery-b31`. Preserve dirty and untracked work on that machine. A bundle carries committed history only. If the branch contains B31, transfer privately with

```sh
git -C /tmp/pricovery-b31/src bundle create ~/Desktop/pricovery-b31.bundle local/pricovery-b31
```

If the branch diverged, also include a temporary ref pointing to the requested commit. If the temporary directory disappeared, first check the parent clone's worktree list, local refs, reflogs and object database. Do not prune or reset. Keep signing material and private web data out of transfers.

Verify the bundle and its heads, import under a separate recovery ref, verify the full commit and tree IDs, inspect merge bases and both sides of the diff with B30 and the latest tip. Read B31's project instructions and ethos. Reproduce in a detached clean B31 worktree first. Branch from the reconciled descendant for the fix. For divergent history preserve both refs, compare patch equivalence, reconcile only independent changes and rerun the failing case on the combined base. Keep local work and the build number intact. Commit completed work on an isolated branch, push it to GitHub and verify the remote hash. Keep the release branch unchanged. No workflow or IPA.

## 2. Phone evidence and failure localization

| Priority | Observed by owner | What remains to establish |
|---|---|---|
| P0 | Fetch & verify new videos leaves the visible reel unchanged. Screenshot 1 shows one scan, zero candidates, zero playback attempts, 0/5 played and 0/3 verified loads. | Were these current counters? Did the tap create an operation? Which WebView received the action? Did a post change? No playback attempt is shown, so a decoder failure is not established. |
| P0 | Screenshot 2 shows Add & Try before the teaching action, which sits below settings. Both controls appear disabled while checking the second of seven examples. Pairing requires another discovery step according to the owner. | Inspect enabled-state order after a real decoded frame, automatic pair routing and every dismissal. |
| P1 | Screenshot 3 opens on a scan error with three recovery paths and settings. The movement screen presents multiple apparent exits. | Distinguish a prompt in a separate session from a prompt on the visible page. Identify the triggered operation before displaying any access claim. |

**First experiment.** On exact B31, launch a clean test profile with a deterministic feed and independent fixture event log. Use native controls to play item A, select it, pair or skip, teach movement, then invoke Fetch once. Screen-record the visible post marker, selected tab and focus. Correlate the control event, handler entry, all guard outcomes, browser instance, attached window, navigation generation, JS result, actual scroll target, active post, candidate filters and current player item at decode. Check the same path via the native source entry and Open Original. Repeat with signed-out and authorized session fixtures. A fixture that works does not reproduce the phone failure. Preserve the failing case and its input before modifying production.

### Historical cause map to retest on B31

All lines below refer to **Palladium/Views/ContentView.swift** at the indicated commit. They are source observations. No runtime execution on B31 was available.

| Historical location | Source finding | Discriminating observation |
|---|---|---|
| [B28 18772–18795](https://github.com/Diddian/Pricovery/blob/2288161e25b92bbcf6e4648791d9f14c28484a6e/Palladium/Views/ContentView.swift#L18772-L18795), B30 17141–17154 and 19214–19250 | B28 combines loading, page, task, profile and revision checks in a silent guard. B30 reads the live page and handles History API changes. Its first busy/profile guard still returns silently. | Log each guard separately with the operation ID. A missing JS dispatch after a tap localizes the failure upstream. |
| B30 19197–19211, 19235, 19272–19285 | The additional-four-examples gate exists, but the explicit test path clears testedDirection, count and batch first. | Do not remove the gate on speculation. Record the actual caller and values on entry. Test retry after direction change and back. |
| [B28 18826–18890](https://github.com/Diddian/Pricovery/blob/2288161e25b92bbcf6e4648791d9f14c28484a6e/Palladium/Views/ContentView.swift#L18826-L18890), B30 16280–16325, 19284–19341 | Native and browser paths create proof scanners. Browser proof starts at the entry and calls more. It can stop before movement if the scanner cannot advance. | Compare visible and executing browser IDs, origin scope, session generation, active post and viewport before and after each await. |
| [B28 14608–14632](https://github.com/Diddian/Pricovery/blob/2288161e25b92bbcf6e4648791d9f14c28484a6e/Palladium/Views/ContentView.swift#L14608-L14632), B30 14853–14867, 14995–15006 | Retained scanner requires a detached view, mounts it behind an opaque cover and restores dormancy. An already attached WebView fails the guard. | Passing the visible view into this method would still fail. Share movement and observation primitives while keeping browser lifecycle separate. Never reparent the visible view. |
| B30 14562–14622, 15050–15078, 15121–15142 | Taught vertical JS already attempts to verify scroll or URL change. Next has a signature check. Later passes can rely on a cumulative movement flag within one call. | Force the first move to succeed, block the second and deliver a delayed preload. The second must receive zero credit. A scroll event alone cannot establish a changed post. |
| B30 19336–19385 | Filtering, deduplication, sampling and field checks happen after discovery. A direction lookup, exclusion, recent item, resource type or scope can remove a candidate before sampling. | Separate raw, in-scope, playable and accepted counts. Explain the first failing boundary and count every rejection. |
| [B28 16643–16699](https://github.com/Diddian/Pricovery/blob/2288161e25b92bbcf6e4648791d9f14c28484a6e/Palladium/Views/ContentView.swift#L16643-L16699), B30 16937–16987 | Trial precedes controls. Staging and pairing are siblings. Sheet dismissal consumes previously staged pairs conditionally. | Test explicit accept, blank draft, swipe-dismiss, back and double-tap. Dismissal alone must have no commit semantics. |
| B30 16790–16804, 16208–16209, 19043–19052, 7986–8027, 4477–4500 | Review sends empty accepted and ignored arrays for .add. Both routes use addTrial, which reconstructs a focus-only item and drops the lesson context. Existing refill may resume without those draft rules. | Keep that item path exclusive to Add Post. Check that the source trial passes the full scoped draft into discovery, projection and subsequent fetches. Inspect B31 independently. |
| B30 3638–3646, 9506, 10843–10884 | Refresh issues work then yields once. The awaited method can finish before discovery settles. | Delay fixture delivery. The indicator should remain tied to the active refresh until new content, an explained stop or cancellation. |

## 3. Decisions and implementation order

1. **P0.** Bind the visible browser to one lesson owner. Record operation and browser identity at the button, then observe movement on that very page. Retain the autonomous scanner exclusively for explicit background testing and refill. Prove the same failing case passes before expanding UI changes.
2. **P0.** Make the verified example immutable for the current draft. The live site can autoplay another post while review is open. Do not let a late frame from the previous player item verify its replacement. On return, reconcile current page position separately.
3. **P0.** Consolidate preview, pairing, movement and review under a single transition owner. Tie fresh batches to rule revisions. Reuse scoped extraction, player, publication and correction services. Remove old competing transitions only after equivalent paths have passed.
4. **P0.** Commit rules and projections together with rollback and cold readback. Demonstration media must never leak into a verified fresh batch. Save resumable drafts independently of publication. A provisional source trial uses those rules without certifying them.
5. **P1.** Align refresh lifetime, presentation hierarchy, error recovery, accessibility and diagnostics across all entry paths. Measure the combined candidate with the same fixtures.

**Source trial contract.** Add & Try uses a consistent snapshot of the current draft. Pass every applicable stream method, movement alternative, pairing, selector, exclusion, photo preference and authorized session scope to the existing source pipeline. Keep exact-post decisions scoped to their post. Reuse the same discovery and refill services as normal playback. Validate individual results, skip examples and duplicates, and update eligible loaded projections without replacing unrelated posts or changing selection unexpectedly. Trial success requires a genuinely usable result. Report how many were found and whether more can load. A zero-result trial returns the precise blocker and next teaching action.

Bind the trial to its profile, canonical source and draft revision. Do not broaden session access or replay Like or other account changes. Stopping a trial restores the previous feed rules and preserves the draft. Editing invalidates superseded trial work. Retrying uses the updated lesson. Restore the draft after relaunch without silently restarting automation. Apply promotes only the reviewed version after verification. Never count trial results as fresh verification evidence or present the trial as permanent learning.

**Other failure modes to prevent.** Never record or replay Like, purchase, consent, delete, sign-in or arbitrary form submission as movement. A recycled element can change function between capture and replay. Re-resolve its role in the active card, validate the navigation target and stop on ambiguity. A debug panel or keyboard can resize the viewport and generate scroll events. Invalidate those measurements and reacquire a settled baseline without restarting the WebView. A different browser session must not explain its own access prompt as a failure of the visible site.

## 4. Executed historical fixture check

**A gap in the test oracle.** B30 `scripts/feed_test/source_lab/server.cjs:161–175,187–197` builds one two-second clip. The server sends it or a byte range of it for each matching non-expired media path. I ran the unmodified B30 server on loopback and fetched IDs 20, 21, 22, 30 and 31. Five successful paths yielded **one unique MP4 and one unique decoded frame at index 12**. All five full SHA-256 values were `485510ae714db1d9a5bb46d5713a57d909ad3a806be5ddeaf1cd2c5ce408a680`. All five YUV420p frame digests were `fd049e2238fdea788014b2217bcb76e3ca598ba068178c3838fc44d241659622`. Raw output is in [the fixture probe](Pricovery-historical-fixture-probe.txt), full file first and FFmpeg frame second under each URL. Server stopped. This is a Linux fixture measurement only.

Check B31 for the same issue. Keep aliases as negative controls. For positive cases, use deterministic, visibly numbered motion clips with distinct pixel content and an independent manifest of expected cards, assets, frame markers and labels. Test two distinct clips sharing their first frame as well. A production app need not download a whole movie to hash it. Pair a stable resource identity with time-separated decoded content evidence, and mark ambiguous matches inconclusive. Use a trusted HTTPS fixture accessible to the device under normal app security policy. Tie unique frame markers to the real current player and an external fixture journal, independent of the app's counters. Never use the page URL as the oracle.

## 5. Proposed source-scoped transition contract

One lesson owner per profile, canonical source listing, authorized session generation and draft revision. Navigation expresses intent. Browser and player services execute commands. Observers emit immutable facts. A validator accepts or rejects each fact. Only an explicit Apply can publish verified rules. Draft checkpoints persist separately. Existing native and browser screens must send the same events. Back, sheet dismissal, debug disclosure and scene reactivation cannot apply, delete or verify a lesson.

| State and primary action | Required observation and next state | Blocked, Edit or Back |
|---|---|---|
| Entry • Find a Video | Show the intended source and prompt to play a video on the visible page. Scan only on intent. | Actual access gate → Continue on Site. No candidate → Play a Video or inspect. |
| Preview • Use This Stream | Active candidate has advancing playback and a newly decoded frame from that item. Freeze source, item, proof and preview. Immediately present pairing. | Pending shows Checking playback. Failed offers retry or another candidate. Back retains valid proof. |
| Pair • Confirm Pair or Skip | Show verified video beside real poster options. Allow any matching order, multiple matches, undo and explicit No Thumbnail. Next is movement. | Empty draft is undecided. Cancel returns to the same verified example. Skip cannot erase an existing confirmed association. |
| Movement • Record Movement | Capture ordered, user-initiated taps, controls, scroll containers, swipe axes and observed outcomes. Show the sequence and allow alternatives. Finish recording explicitly. | Retry one step or replace one alternative. No irreversible site actions. Include all demonstrated posts in exclusions. |
| Verify A • Try Movement | Capture a settled baseline, then replay on the attached visible WebView. Confirm a changed active post and fresh playable frame in the same attempt. Show the resulting post. | No movement → Teach Movement Again. Changed post with no stream → Play This Video. A manually assisted result is tagged separately. |
| Labels • Review Matches | Select by tap, highlighted slider or typed match. Show actual scoped title, description, thumbnail and optional interest controls. Support ordered alternative selectors. | Allow Skip. Missing values stay missing. A field that matches multiple cards requires disambiguation. Never substitute the site title as a verified video title. |
| Verify B • Check New Posts | Separate unseen batch with extracted values and pair previews per post. User corrects the mismatched field only. | Preserve unaffected rules and valid movement proof. Recheck changed fields on different posts. Never count the correction example as fresh. |
| Verify C • Test Together | Disjoint fresh batch using the exact current movement, stream, association and selected field rules together. Show passed, absent and unresolved fields individually. | Optional missing labels never block playback. Leave an unproven optional rule out of publication with explicit review. Retest any changed combined rule set. |
| Automated refill • Test Automatic Loading | Separate clearly identified background scanner. Require five new playable identities over at least three independently evidenced advances in the proposed preservation test. | A hidden scan cannot complete A. No automatic replay → retain draft and last verified source. Distinguish finite end, expired session and timeout. |
| Review • Apply to Source | Show scope, verified examples, pairings, extracted values, exceptions and changes. Compare saved revision, persist atomically, read back and update matching loaded and future items. | On conflict reload or rebase the draft. On write failure roll back all changes. No success before readback. |
| Applied • View in Tapes | Show source receipt and first verified unseen playable post. Explore selects the same identity. Preserve unrelated ordering, preferences, Library and Download references. | If no unseen playback is ready, explain the reason and offer retry. Never present an old queued item as a new result. |
| Revisit • Continue Teaching | Load the saved draft and show the next unfinished action, or Review & Apply if complete. | If evidence is stale, reopen only the affected check. A failed trial must never reset progress. |
| Secondary • Add & Try | Use the current draft to acquire and validate eligible posts from the source. Keep all results provisional in the shared feed. | No change to verified rules, session authority or proof count. Zero results → explain and resume. Stop Trial preserves the draft. |

### Per-attempt invariant

* Issue an operation token with a monotonic start, stage, attempt, round, browser instance, profile, source, session, rule revision and initial document generation. Fence every callback, timeout, cancellation and cleanup with the token. Permit only an observed, authorized same-source navigation to replace the document generation. A stale completion cannot clear a newer task.
* Capture active post identity, asset evidence, target container, viewport and document state before acting. Baseline preloaded cards separately. Resolve a safe target for each recorded step at replay time. Observe real offset, navigation or active-card transition following the issued action. A CSS transform or virtualized post can advance at a constant offset. Require corroboration such as changed visible geometry and active card, not a MutationObserver notification alone.
* Require a different, attributable post and asset after the action, neither previously credited nor a demonstration, duplicate, excluded post, ad or unrelated preload. A known preloaded clip can qualify only after it genuinely becomes the new active post. Require frame evidence bound to that asset and attempt. Reject a changed URL with recycled content and a different frame of the same playing video. If identity cannot be established, say so.
* Reset attempt evidence before every new action. Count a round once. Never carry movement credit to a later scan. Apply independent deadlines to navigation, settling, discovery and playback. End once with an explicit result, preserving usable earlier proof. On profile change, invalidate work and withhold the prior profile's draft from display. On interruption, pause and reacquire a settled baseline before retry.
* Keep source listing ownership distinct from detail-page attribution. Bind each field to the same card and post as its asset. Preserve post-only corrections, explicit photo preferences and verified alternatives. Reject stale persistence if the scope, session, revision or proof digest changed.

### Operation feedback and debug contract

Acknowledge the tap before asynchronous work. Show “Trying your swipe” when dispatched, “Waiting for a new post” after dispatch, “Checking playback” only after selecting a candidate, and “2 new videos played” only after two valid receipts. Say “No new post detected. Teach movement again.” when stationary. If movement succeeded and every candidate was filtered, show the dominant cause and a targeted action. An interrupted or timed-out operation is retryable. Exhaustion requires an actual end signal.

Advanced Debug defaults off. Keep the same WebView, player, task identity and accessibility focus when expanding it inline. Render a read-only bounded snapshot. Proposed limit is 128 events and 64 KiB of serialized JSON, evicting whole older events and reporting a dropped count. Copy and export require explicit user action. Keep raw page text and example previews in the immediate review UI only.

| Diagnostic group | Allowed evidence |
|---|---|
| Scope | Schema version, stage, operation, round, attempt, monotonic elapsed ms, per-run opaque source and browser aliases, visible or hidden, generation, draft version |
| Action | Requested and executed step type, axis, container alias, offsets, bounds, navigation type, before and after post and asset aliases |
| Discovery | Sanitized selector structure and alternative index, match count, scoped candidate counts, rejection histogram and deduplication reason |
| Playback | Current-item match, decoded frame count, time delta, result, failure category, timeout phase |
| Apply | Expected and observed revision aliases, affected item counts, readback, rollback outcome, exact guard code and recovery action |

Use an allowlist before buffering. No URLs, query strings, tokens, cookies, headers, raw CSS attributes, typed values, page text, arbitrary error strings, screenshots, account IDs or stable cross-session hashes in JSON. Test sensitive canaries in every input including failure descriptions. Debug on and off must produce equivalent state transitions.

## 6. Interaction inventory for B31 reconciliation

This is a route-level inventory based on the screenshots and B30 ContentView.swift. It is **not** a completed recursive B31 control audit. Line anchors below are B30 only. For each B31 control, trace the enabled and disabled states, every child and alternative exit, and the receiving owner at runtime. Check that the selected post and presentation focus survive the return.

| Intent and entry → child / alternate exit | Intended owner → state and immediate feedback | Outcome, retry and return |
|---|---|---|
| Tapes top-left → Profiles → select, create or delete → cancel confirmation (10995–11026, 19734–19895) | Profile owner switches scope once, cancels old work, shows active profile. | Read back scope after restart. Cancel leaves profile and playhead intact. |
| Profiles → Sources → add URL / provider → choose feed → preflight → Teach or separate Add Post (20400–20660) | Source owner shows intended listing, preview and explicit decision. | Preserve verified listing parent across detail and SPA navigation. Invalid input returns to editable URL. |
| Sources → reorder / enable / edit address → save or cancel (20233–20369) | Source store applies scoped changes, explains scheduling priority separately from mixed ranking. | Verify durable order and rollback failed edits. No unrelated reset. |
| Tapes bottom-right → Like / double-tap / less → first-use inspector → pick, no button or close (9728, 11044–11053) | Preference service acknowledges local choice. Separate exact-post website feedback requires the taught control. | Never send a site action to another card. Report partial failure. Preserve existing action bar and return focus. |
| More → Correct media → ad / thumbnail / hide / real photo → pair → find more (10641–10689, 11028–11043) | Correction owner shows affected item and scope. Pairing uses the same draft as Teach. | Confirm multiple non-adjacent matches. Undo a pair, reopen without losing others, cancel without publication. |
| More → Source controls → Teach / Open Original → browser back or close (11053, 20250–20284) | Route owner consumes one intent. Open Original stays passive. Teach starts at the appropriate lesson state. | Reuse exact visible source if valid. Explain lost JS context. Return to selected tape. |
| Source controls → directions / hide images / session / retry / diagnostics / saved lesson → edit / reset feedback (19927–20154, 20233–20399) | Source owner shows current scope and saves explicit edits. Reset requires clear consequence and cancellation. | Verify persistence, retry failed write, return to same source. Avoid treating Done as Apply. |
| Teach → Review examples → change, retry, exclude or Use This Stream → Pair / Skip (16046, 16542, 16576–16989) | Lesson owner resets preview evidence on selection change. Successful selection leads immediately to the pairing decision. | Reject old frame callbacks. Back restores selected example. Secondary trial leaves draft intact. |
| Sources → incomplete source / trial → Continue Teaching | Lesson owner restores checkpoint, next step and review summary. | Resume after restart, repair expired evidence and return to the same source. Discard requires confirmation. |
| Teach → secondary Add & Try → Tapes / Explore → Source Controls | Feed owner uses current scoped draft for provisional discovery and refill. | Stop Trial or Continue Teaching. A blocked trial returns to its failed step. No saved rule replacement. |
| Pair → photo and video pickers → preview / undo / another pair / find more / swipe-dismiss (2890, 16748, 16976, 17492) | Pair editor previews both sides, exact ownership and unsaved change count. | Explicit confirm or skip only. No commit on generic dismissal. Reopen exact draft. |
| Movement → Fine Tune → record alternative / replay / stop / retry | Lesson owner shows action, target and actual post change on the visible page. | Preserve previous evidence on failed alternative. Offer manual demonstration without certifying replay. |
| Labels → role → tap / slider / text → preview / add alternative / remove / cancel (9563, 17155, 18849–18851) | Inspector highlights the selected element, reads actual text and card association. | Escape restores scroll and focus. Wrong selector edits only that rule. Unmatched optional labels remain optional. |
| Browser → access prompt / choose section / use session / retry (18805–18851) | Session owner displays matching origin and authorized profile scope. | Cancel leaves session policy unchanged. Retry only after access or scope is restored. |
| Verify A / B / C → review mismatches → edit / retry → automatic test → Apply | Validator shows independently credited posts and failed fields. Source store confirms revision and readback. | A failed round cannot erase prior valid proof or publish a partial lesson. Restore review after failure. |
| Advanced Debug → expand → copy / share → cancel | Read-only diagnostic view discloses sanitized evidence, copy confirmation or export failure. | Retain browser, focus, selected post, task and elapsed clock. |
| Tapes / Explore → pull to refresh / tail / retry (3638–3646, 9506, 10843–10884) | Shared feed owner coalesces triggers, reports real active work, appends validated items. | Preserve scroll anchor and order. Explain no growth. Repeated pulls cannot race or duplicate. |
| Explore → loaded search / site discovery → select result (9406–9563) | Local search stays local. Opening a loaded item selects the same Tapes identity. | Return to filtered gallery and previous position. Preserve Library as an independent context. |
| Library → collection / playlist → edit / delete / replay / dismiss (21174–21445) | Library owner keeps saved media identity, title overrides and playback position. | Cancel destructive actions without writes. Verify offline replay and return after source edits. |
| Tapes → Share or Download → system share / item picker / queue → retry / cancel / result (840–887, 10674, 10790) | Download owner retains exact item identity. Explicit result differentiates queued and complete. | Cancel returns to same tape. No duplicate job, wrong listing URL or unapproved private link. |
| Settings → viewing history clear / exclusions → confirm path or host / cancel (20176, 20624–20631) | Preferences owner identifies data scope and effect. | Verify cancellation, scoped deletion and preserved unrelated rules after restart. |

### Presentation checks

Use Apple's [Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding) and [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons) guidance for one contextual action beside its evidence. Keep it visible in a safe-area action region, with a meaningful disabled reason. Use [Disclosure controls](https://developer.apple.com/design/human-interface-guidelines/disclosure-controls) for secondary settings and [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets) for focused decisions with reliable cancellation. Follow [Progress indicators](https://developer.apple.com/design/human-interface-guidelines/progress-indicators) for actual work lifetime and [Layout](https://developer.apple.com/design/human-interface-guidelines/layout) for resizing and safe areas.

Test at 375 pt and a wider iPhone width, default text and accessibility XXXL, keyboard open, light and dark appearances, VoiceOver, Reduce Motion and Reduce Transparency. Allow controls to stack. Check 44 × 44 pt hit areas, labels, reading order, visible focus, contrast and focus restoration. Use native platform materials where appropriate. Avoid decorative layers over video. Reduce animation without obscuring the actual post change. Do not rely on color or motion alone.

## 7. Predeclared acceptance matrix

HARDEN, user-facing, **BLOCKED**. Baseline observation codes are O for owner-reported failure and U for unexecuted. Every row on the combined candidate is unexecuted. All rows mandatory. Weights total 100. Verified pass weight is 0 of 100, a coverage statement only. Require all mandatory gates and at least 90% under the project ethos. No combined candidate exists. Last known working native revision for this loop is unknown.

Use the same seeded profile, fixture manifest, source version, target device, network script and native UI interactions on exact B31 and the combined candidate. Start each case clean unless it explicitly resumes state. Execute through the installed app's controls with real WKWebView and AVPlayer. Preserve test-run metadata, screenshots, accessibility trees and independent fixture evidence for each transition. Repeat critical journeys on a physical iPhone. Record simulator and phone separately.

| ID | Weight | Base | Fixture and sequence | Pass oracle and forbidden side effects |
|---|---:|---|---|---|
| G01 | 5 | U | Resolve exact tree, record device and OS, reproduce owner path, compare reconciled tip. | Failure localized before fix, same oracle after. No work lost or version change. |
| G02 | 6 | O | Clean source, play-on-tap video, browse two previews, delay old frame, select second. | One visible primary. Only the current item's advancing decoded frames enable Use This Stream. |
| G03 | 6 | O | Pair photo 3 to video 1, pair another, undo one, dismiss, reopen, skip. | Immediate pairing choice, valid proof retained, no automatic save or standalone paired covers. |
| G04 | 14 | O | Three recycled slots, static URL, distinct numbered assets. Teach and replay visible next. Block attempt two and inject a delayed preload. | Independent log and phone show the new post and decoded asset on attempt one. Zero credit on attempt two. |
| G05 | 8 | U | Record nested vertical swipe, finite horizontal lane, alternate Next and multi-step card-to-player. Also require a trusted gesture. | Correct container and order. No incidental gallery or site reaction. When automation fails, explain why and lead with reteaching. Reopen at that step with the draft intact. |
| G06 | 7 | U | B with text, tap, slider and alternate selectors, duplicate titles, absent fields, swapped cards, wrong associations. | Match correct card only, show real values, keep optional omissions playable, edit only affected proof. |
| G07 | 8 | U | C on disjoint posts with combined draft. Inject duplicate under new URL, ad, poster, recycled slot and repeated clip. | Correct movement, classification, fresh decoded media and selected fields together. No reused proof. |
| G08 | 6 | U | Finish the full journey without invoking Add & Try. Repeat with an incomplete lesson, then run the separate autonomous test. Exercise G08a–d below. | Trial remains optional and uses the scoped draft across posts. Five unseen playable identities and three independently advanced loads required for automatic proof. |
| G09 | 9 | U | Apply, interrupt write, retry, race another revision, cold reopen with two profiles and sibling listings. | Atomic rollback or readback. Loaded and future items update under one owner. Preferences, selected tape and other scopes intact. |
| G10 | 7 | U | Pull Tapes and Gallery, hit both tails, delay response, reconnect, exhaust and relaunch. | Real indicator lifetime, shared selection and append-only order. Exercise 12 initial, nine ahead, five per refill with three successful successive refills where available. |
| G11 | 6 | U | Zero candidates, prompt, expired URL, offline, timeout, double-tap, back, background, stale callback and switch profile. | One terminal result per operation, useful next action, no stale write, duplicate action or cross-profile state. |
| G12 | 5 | O | Toggle debug during movement and decode, inject sensitive canaries, copy, export and cancel. | Actionable status, equivalent evidence, bounded parseable output, no secrets or raw content. |
| G13 | 5 | U | Traverse mapped routes, nested exits, corrections, feedback, Library, Downloads, Share and source edits. | Existing working paths preserved. No unwanted side effects or lost return context. |
| G14 | 5 | U | Narrow and large-text runs with assistive settings. Observe novice, regular and advanced participants independently. | Primary reachable without scrolling, focus restored, clear recovery. Document where each participant needed help. |
| G15 | 3 | U | Repeat cold and warm runs with identical fixture timing and seven mixed sources. Measure memory after closing lessons. | No stale leases, growth across repeated close cycles, duplicate browser work or unexplained responsiveness regression. |

### Mandatory G08 checks within its existing weight

* **G08a · Uninterrupted teaching.** Start at Teach and complete A, B, C, verification and Apply without touching Add & Try. Check the primary control after every transition, including errors. No trial action blocks or outranks the next teaching step.
* **G08b · Resume.** Close and force-quit after pairing, failed movement, corrected labels and completed verification before Apply. Reopen through Sources and from trial media. Assert exact step, selected examples, pair decisions, alternatives and uncommitted changes survive. Repeat with expired access, failed storage, cancel, discard and another profile. No cross-profile display or loss of unrelated edits.
* **G08c · Provisional source.** Seed a listing where three new clips need the draft stream method, two covers and titles need the draft association rules, and one ad must be excluded. Include a later batch behind a taught movement. Assert the three distinct clips appear once in the shared feed with correct fields and no cover-only entries. Check the next fetch uses the same draft. Repeat with zero new clips and a stalled swipe. No demonstration substitution or success message when empty.
* **G08d · Reversibility.** Stop a trial, edit a selector and retry. Delay the old callback until the new run starts. Verify stale results are dropped, prior saved rules remain intact, Continue Teaching resumes the correct draft and Apply publishes only the reviewed version. Test the separate Add Post path still adds only its requested item.

### Measurement and automation protocol

For timing, collect at least 20 comparable runs per condition and retain failures and timeouts in the denominator. Report median, p95, failure count and raw observations per device. Measure tap to first changed UI frame, play intent to first decoded frame, movement dispatch to verified new frame, and refresh start to first appended playable item and terminal result separately. Use monotonic signposts and a screen recording. Measure app and WebKit memory separately with Instruments, including peak and post-dismissal values. Compare repeated cycles against an idle control and investigate any persistent increase. Proposed regression flags are p95 feedback above 100 ms or a greater than 10% p95 slowdown on matched successful runs. These are investigation thresholds, not results. No baseline or final native metrics are available.

Automate through the real app target. Historical B30 `scripts/feed_test/ui16/PairUITests.swift` exercises old pairing screens. Check B31 target membership and do not count a standalone preview harness. Add deterministic trace checks for invalid transitions, cross-owner callbacks, replay freshness and publication rollback. Reuse Blood only if a development-only assertion over real Swift observations detects a regression the native suite does not already catch. Existing B30 `scripts/blood/shadow_refill.blood` illustrates trace use. No new executable checks were written or run against B31.

**Exit criteria.** Exact B31 failure reproduced, same cases pass on the combined code, native artifacts and physical acceptance recorded separately, performance compared and no unresolved observed defect. A passing fixture, compilation or successful package alone cannot close this issue.
