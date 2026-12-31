# R6 source teaching review

This follow-up starts from B28.5 (`3ca087b`). It preserves the B28 and B28.5 release branches.

| Reported behavior | Acceptance check |
| --- | --- |
| Teaching controls were scattered across the source list, diagnostics, and browser | Open **Source Control** from the Tape or source list. Change directions or session permission there. Tap **Teach** to open the original page. Tap **Label Elements**, then **Save Label** and **Confirm Teaching**. |
| A visible page looked like it had no access | **Review Teaching** distinguishes a page read, visible text, an exact post match, and a playable preview. For a history-only navigation the check reads the current web address again. A new scan stopped by a site prompt gives a retry path. |
| Done closed teaching without applying the title | In review, check the text and tap **Apply post text to Tapes**. The app rereads the post and saves its title and description under its source and profile. Tapes puts the site name, post title, and description on separate lines when present. Refresh and reload preserve the text for the same post. |
| Pairing stopped after one example | Add a pair, choose another thumbnail and full video in the same picker, then apply the batch. One failed validation or write leaves the feed unchanged. Applying exact pairs returns to Tapes. Source Control offers further teaching when needed. |
| Teaching looked different from the rest of the app | **Teach**, **Save Label**, **Confirm Teaching**, and the review/apply actions use native glass button styles on iOS 26 with bordered styles for Reduce Transparency or older iOS versions. Preview and captured text use standard navigation and list surfaces. |

For a reusable lesson, tap **Verify & Teach Source**, review three unseen playable posts, then tap **Apply Lesson to Source**. A separate detail layout can supply text for an exact matched Tape. The existing reusable proof applies to the feed layout. A rotating page with no stable media or post identity can show inspected text but cannot safely assign it to a Tape.

The regression suite exercises source isolation, identical and changed media URLs, profile persistence, and ambiguous identity. The compiled Swift pair fixture uses the production correction method to check two-pair installation, slot order, and rollback on a wrong source or simulated write failure. The browser lab covers twelve local pages with delayed, opaque, or rotated media as well as clean direct sources. Linux did not verify native glass rendering, WebKit/AVPlayer integration, or provider playback on a device.
