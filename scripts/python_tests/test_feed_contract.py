"""Structural boundaries. Runtime playback still needs an iPhone."""
from pathlib import Path
import unittest

source = (Path(__file__).resolve().parents[2] / "Palladium/Views/ContentView.swift").read_text()
model = source.split("class PricoveryFeedModel")[1].split("struct PricoveryFeedView")[0]

class FeedContract(unittest.TestCase):
    def test_no_seed(self):
        self.assertFalse("youtube.com" in model)
        self.assertTrue("defaultProfile" in model)
    def test_no_page_player(self):
        self.assertFalse("PricoveryInlinePlayer" in source or 'kind = "inline"' in model)
    def test_validation_before_admission(self):
        self.assertTrue("admitValidated" in model and "candidate.rejected" in model)
    def test_measure_buffer(self):
        self.assertTrue("loadedTimeRanges" in model and "buffer.ready.count" in model)
    def test_refill(self):
        self.assertTrue("refill.page" in model and "pageOffsets" in model)

    def test_explore_refill_starts_early_and_carries_its_budget_to_scanner(self):
        view = source.split("private struct PricoveryExplore:", 1)[1].split("private struct PricoveryElementCandidate:", 1)[0]
        self.assertIn("exploreThreshold = 24", source)
        self.assertIn("exploreBatch = 16", source)
        self.assertIn("remaining <= FeedRefillWindow.exploreThreshold", model)
        self.assertIn("batchLimit:goal", model)
        self.assertIn("batchLimit:remaining", model)
        self.assertIn("min(batchLimit,goal)", source)
        self.assertIn(".onChange(of:items.last?.id)", view)
        self.assertIn(".onChange(of:model.refilling)", view)
        self.assertIn("guard PricoveryLoadedSearch.Query(model.exploreQuery).terms.isEmpty", view)

    def test_tail_fallback_covers_both_surfaces_and_all_idle_sources(self):
        view = source.split("private struct PricoveryExplore:", 1)[1].split("private struct PricoveryElementCandidate:", 1)[0]
        self.assertIn("exploreTailCount = 4", source)
        self.assertIn("tapesTailCount = 2", source)
        self.assertIn("items.suffix(FeedRefillWindow.exploreTailCount)", view)
        self.assertIn("mountedTiles.contains($0.id)", view)
        self.assertIn("inventory.suffix(FeedRefillWindow.tapesTailCount)", model)
        self.assertIn("queueTailRefill(tail.id,owners:owners)", model)
        self.assertIn("queueTailRefill(tailID,owners:owners)", model)
        self.assertIn("refills[$0] == nil && !restarts.contains($0)", model)
        self.assertIn("Set(owners).subtracting(pending)", source)
        self.assertIn("guard !idle.isEmpty else { return false }", source)
        self.assertIn("guard enabled, automatic, !loading", model)

    def test_tail_fallback_appends_through_the_retained_source(self):
        self.assertIn("let appendOnly = request?.appendOnly == true", model)
        self.assertIn("(exploreBrowsing || appendOnly) && cursors[url]?.canAdvance != true", model)
        self.assertIn("if refills[owner]?.request?.appendOnly != true", model)
        self.assertIn("if !appendOnly && !refreshInProgress { rankPending() }", model)
        tail = model.split("private func queueTailRefill(", 1)[1].split("private func scheduleRefill(", 1)[0]
        self.assertNotIn("refresh(", tail)
        self.assertNotIn("selected =", tail)
        self.assertNotIn("removeAll(", tail)

    def test_double_tap_and_like_button_use_shared_website_teaching(self):
        view = source.split("private struct PricoveryFeedView:", 1)[1]
        gesture = view.split("private func media(", 1)[1].split("private func ", 1)[0]
        self.assertIn("case .first(let value): like(clip,toggle:false,origin:value.location)", gesture)
        self.assertIn("like:{ point in like(clip,toggle:false,origin:point) }", gesture)
        self.assertIn('feedbackAction(clip,positive:true,liked:liked)', view)
        self.assertIn('Image(systemName:positive ? (liked ? "heart.fill" : "heart") : "hand.thumbsdown")', view)
        self.assertIn('if positive { like(clip) } else { interest(clip,positive:false) }', view)
        self.assertIn("saved = interest(clip,positive:true,toggle:toggle)", view)
        self.assertIn("model.feedback(clip,delta:positive ? 3 : -3,toggle:positive && toggle)", view)
        self.assertIn("lesson.hasVerifiedControl", view)
        self.assertIn('"Identify Interested control"', view)
        self.assertIn("showFeedbackLesson(visit,clip:clip)", view)

    def test_website_like_reuses_the_live_page_or_exact_post(self):
        self.assertIn("else if let lesson, lesson.hasVerifiedControl, validInterestOwner(lesson) { model.sendWebsiteLike(clip,visit:lesson) }", source)
        self.assertIn("verifiedOriginal(clip,owner:owner)", model)
        self.assertIn("PricoveryWebsiteControl.loadAndLike(visit,signedIn:signedIn", model)
        self.assertIn("private var websiteLikeWork: Task<Void,Never>?", model)
        self.assertIn("guard websiteLikeWork == nil", model)
        self.assertIn("setDormant(web,true)", source)
        self.assertIn("usesRetainedWeb = retainedWeb != nil", source)
        self.assertIn("guard originalWebsiteWeb == nil, interestWebsiteWeb == nil", model)

    def test_shadow_slot_is_shared_by_feed_refill_and_user_selection(self):
        self.assertIn("shadowSlot.claim(request,browserBorrowed:originalWebsiteWeb != nil || interestWebsiteWeb != nil)", model)
        self.assertIn("for other in Array(cursors.keys) where other != owner", model)
        self.assertIn("if let position = cursor.checkpoint { shadowCheckpoints[owner] = position }", model)
        self.assertIn("followSelectedSource(current,earlier:earlier)", model)
        self.assertIn("self.ownsTapeSelection(selection)", model.split("private func alignShadow(", 1)[1])
        self.assertIn("await acquireShadow(owner,profile:profile,token:token", model)
        self.assertIn("let suspend = passive || value", source)
        self.assertIn("if passive { await web.setAllMediaPlaybackSuspended(true) }", source)

    def test_direct_mode_requires_verified_native_resolution_and_exact_identity(self):
        self.assertIn("PricoveryTeachingIdentity.post(post) != nil", model)
        self.assertIn("loaded.allSatisfy { directTapeProofs[$0.id] != nil }", model)
        self.assertIn("!shadowRequiredTapes.contains($0.id)", model)
        self.assertIn("recordDirectProof(clip,verified:true)", model)
        self.assertIn("let scanFirst = !directSource && threadsPost == nil", model)
        self.assertIn("if directTapeProofs[clip.id] != nil", model)

    def test_async_original_checks_the_same_selection_scope(self):
        original = model.split("    func openOriginal(", 1)[1].split("    fileprivate func sendWebsiteLike(", 1)[0]
        self.assertIn("let selection = tapeSelection(clip)", original)
        self.assertEqual(original.count("ownsTapeSelection(selection)"), 2)
        self.assertIn("selection.matches(profile:profileID,generation:generation,id:selected", model)
        self.assertIn("selectionRevision &+= 1", model)

    def test_glass_is_scoped_to_navigation_and_playback(self):
        view = source.split("private struct PricoveryFeedView:", 1)[1]
        lower = view.split("private func overlay(", 1)[1].split("private func ", 1)[0]
        self.assertNotIn("PricoveryGlassChrome", lower)
        self.assertIn("PricoveryGlassChrome<Surface: Shape>", source)
        self.assertIn("if reduceTransparency", source)
        self.assertIn("glassEffect(interactive ? .regular.interactive()", source)
        self.assertIn("frame(width:44,height:44)", source)

    def test_bookmarks_and_downloads_are_separate(self):
        actions = source.split("private func bookmarkAction(")[1].split("private func overlay(")[0]
        self.assertNotIn('.confirmationDialog("Save media"', actions)
        bookmark, download = actions.split('Button("Download media",')
        self.assertIn("bookmarks.add(", bookmark)
        self.assertNotIn("onDownload(", bookmark)
        self.assertIn("downloadMedia(clip)", download)
        action = source.split("private func downloadMedia(",1)[1].split("private func ",1)[0]
        self.assertIn("model.authorizedDownloadURL(captured,authority:authority)", action)
        self.assertIn("onDownload(url.absoluteString,captured.image,captured.identity", action)
        self.assertNotIn("onDownload(clip.sourceURL)", source)
        storage = source.split("final class PricoveryBookmarks:")[1].split("struct PricoveryBookmarkList")[0]
        self.assertIn(".completeFileProtection", storage)
        self.assertIn("owner == profile", storage)
        for forbidden in ("runDownloadFlow(", "URLSession.", "cookieFile", "SavedDownloadItem("):
            self.assertNotIn(forbidden, storage)

    def test_library_displays_both_collections(self):
        file = Path(__file__).resolve().parents[2] / "Palladium/Views/Tabs/SavedDownloadsTabView.swift"
        tab = file.read_text()
        self.assertIn("PricoveryBookmarkList(onPlayLiked:onPlayLiked,position:$position)", tab)
        self.assertIn("SavedDownloadScanner.topLevelItems", tab)
        self.assertIn("PricoveryReplay(entry:item)", source)
        self.assertIn("guard !replaying else { return }", model)

    def test_clean_screen_has_return_path(self):
        self.assertIn('if clean { showFullScreen(false) }', source)
        self.assertIn('if (!clean || keepTimeline)', source)
        self.assertIn('.accessibilityAction(.escape)', source)
        self.assertIn('reduceMotion ? .opacity', source)

    def test_browser_inspection_is_scoped_and_passive(self):
        inspector = source.split('static let inventory = #"""')[1].split('"""#')[0]
        self.assertIn("location.origin !== origin", inspector)
        self.assertIn('forKey:id + ".inspectPrompts"', source)
        self.assertIn("let observe = status == 2 && inspecting(url,profile)",source)
        self.assertIn("guard status != 3 && (status != 2 || observe)",source)
        self.assertIn('if SitePrivacy.inspecting(current,profileID) { inspect(prompt:true) }',source)
        for forbidden in ("fetch(", "click(", "XMLHttpRequest", "document.cookie", "submit(", "innerText"):
            self.assertNotIn(forbidden, inspector)

    def test_single_catalog_and_profile_boundaries(self):
        self.assertIn("var pages: [PricoveryClip] { clips + pending }",source)
        self.assertIn("ForEach(model.pages) { clip in",source)
        self.assertIn("model.jump(item.id)",source)
        self.assertIn("play(clip.id,results)",source)
        self.assertIn(".id(feed.profileID)",source)
        self.assertIn("items.first(where:", source)
        self.assertIn("entry.owner", source)
        self.assertIn("model.library = bookmarks", source)
        self.assertNotIn(".tag(AppTab.console)",source)
        self.assertNotIn("Toggle(\"Prefer vertical",source)

    def test_media_double_tap_is_exclusive_in_all_player_modes(self):
        surface = source.split("private struct PricoveryPlayerSurface:", 1)[1].split("private enum SitePrivacy", 1)[0]
        self.assertIn("tap.require(toFail:doubleTap)", surface)
        self.assertIn("doubleTap.numberOfTapsRequired = 2", surface)
        double_tap = surface.split("private func doubleTapped(", 1)[1].split("override func", 1)[0]
        self.assertIn("likeAction?(gesture.location(in:self))", double_tap)
        self.assertNotIn("tapAction?()", double_tap)
        media = source.split("private func media(_ clip:", 1)[1].split("private var feedHeader", 1)[0]
        self.assertIn('SpatialTapGesture(count:2,coordinateSpace:.named("tapeActionSpace")).exclusively(before:TapGesture())', media)
        self.assertNotIn("if landscape && !clean", media)

    def test_explore_shows_only_media_in_the_grid(self):
        explore = source.split('private struct PricoveryExplore: View {')[1].split('private struct PricoveryInterestVisit:')[0]
        tile = explore.split('private func tile(')[1].split('    var body: some View')[0]
        self.assertIn("PricoveryArtwork(", tile)
        self.assertIn("play(clip.id,results)", tile)
        self.assertIn(".accessibilityLabel(", tile)
        for label in ("Text(", "Label(", "VStack(", "Capsule("):
            self.assertNotIn(label, tile.split(".accessibilityLabel(")[0])
        self.assertNotIn(".navigationTitle(", explore)
        self.assertNotIn("model.activeProfile.name", explore)
        self.assertIn("LazyVGrid(", explore)
        self.assertIn("model.exploreQuery", explore)
        self.assertIn("feed.requestExploreSearch()", source)
        self.assertIn("exploreSearchOpen = true", source)
        self.assertIn("model.exploreSearchOpen", explore)
        self.assertIn("exploreSearchOpen = false",model)

    def test_teaching_has_a_card_and_queue_entry_point(self):
        for phrase in ('Menu("Correct media"', 'Button("This is an ad"', 'Button("This is a thumbnail"',
                       'Button("Teach full links"', 'Button("Teach an ad layer"', 'model.teach(clip,as:.thumbnail)', 'model.teach(clip,as:.ad)'):
            self.assertIn(phrase,source.split('private func more(_ clip:')[1].split('private func descriptionContent(')[0])
        menu=source.split('private func more(_ clip:')[1].split('private func descriptionContent(')[0]
        self.assertNotIn('model.routeSummary(clip)',menu)
        self.assertNotIn('Section("Teach this website")',menu)
        self.assertIn('if let lesson = correction',source)
        self.assertIn('Button("This is a thumbnail"',source.split('private func entry(_ item:')[1])

    def test_website_tools_require_explicit_teaching_actions(self):
        teaching = source.split("private struct PricoveryNativeTeaching:", 1)[1].split("private struct PricoveryFeedReview:", 1)[0]
        self.assertIn('Button(gatedSource ? "Troubleshoot on site" : "Teach or troubleshoot on site")', teaching)
        self.assertIn('.fullScreenCover(isPresented:$showWebsiteTools', teaching)
        self.assertIn('PricoveryBrowserView(url:entry', teaching)
        self.assertIn('initialExamples:examples,initialIgnored:ignored', teaching)
        self.assertIn('if correction == .ad || originalWebsite != nil { showWebsiteTools = true }', teaching)
        self.assertNotIn("PricoveryBrowserView(", model)

    def test_fresh_refill_requires_validation_from_its_own_attempt(self):
        admission = model.split("private func admitValidated(", 1)[1].split("private func sampleBuffer(", 1)[0]
        append = model.split("func append(_ items:", 1)[1].split("func installReviewed", 1)[0]
        self.assertIn("guard players[clip.id] != nil || images[clip.id] != nil", admission)
        self.assertIn("queuedRefillAttempt.removeValue(forKey:clip.id)", admission)
        self.assertIn("freshRefillAttempt[owner] == attempt", admission)
        self.assertIn("freshRefillAttempt[owner] == refillAttempt", append)
        self.assertIn("queuedRefillAttempt[clip.id] = refillAttempt", append)

    def test_parallel_ready_path_guardrails(self):
        body=model.split('private func startAlternate(')[1].split('private func yieldSlowCandidate')[0]
        for required in ('!self.dragLock','self.scrubbingID == nil','self.generation == token','self.profileID == owner',
                         'self.admitValidated','self.isExcluded(candidate)','!Task.isCancelled','self.selected !=','directOnly:true'):
            self.assertIn(required,body)
        self.assertIn('cancelAlternate()',model.split("func stop(preservingPump:")[1].split("func activate(")[0])

    def test_repeated_work_has_a_defined_owner(self):
        self.assertIn('ranking.topics(for:',model)
        self.assertIn('private var historyIndex:', source)
        self.assertIn('private var likedIDs:', source)
        self.assertNotIn('return collections.history.contains',source)
        self.assertIn('self.generation == token',model.split("private func newScanner")[1].split("func retryListing")[0])
        self.assertIn('guard await acquireFeedPython()',model.split("for route in routes {")[1].split("if route ==")[0])
        self.assertNotIn('pools[winner]?.removeFirst()',model)

    def test_photo_recheck_and_authorization_together(self):
        body=source.split("static func settleVisual(")[1].split("static func read(")[0]
        self.assertIn('start.recheck',body)
        self.assertLess(body.index('SitePrivacy.apply('),body.index('await read('))
        self.assertIn('status == 2 || status == 3',body)
        self.assertIn('web.url == page',body)
        self.assertIn('result.recheck',source)


    def test_refill_is_owned_per_source_and_separate_from_playback(self):
        self.assertIn('private var refills: [URL:', model)
        self.assertIn('self.refills[url]?.id == stamp',model)
        self.assertIn('refills.count < limit',model)
        self.assertIn('refills[$0.key] == nil',model)
        pump=model.split('private func pump()')[1].split('@Published var waitingID')[0]
        self.assertNotIn('await self.fetch(',pump)
        self.assertIn('guard !self.pending.isEmpty, firstRefresh != nil || self.exploreBrowsing || playableAhead < limit else { break }',pump)
        retry=model.split('func retryListing')[1].split('private var cursors')[0]
        self.assertIn('cancelRefill(owner)',retry)
        self.assertNotIn('cancelRefills()',retry)
