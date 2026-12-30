"""Build 10 wiring checks. These run without Xcode and cannot certify native behavior."""
from pathlib import Path
import re
import unittest

root = Path(__file__).resolve().parents[2]
views = root / "Palladium/Views"
swift = (views / "ContentView.swift").read_text()
tabs = views / "Tabs"
console = (tabs / "ConsoleTabView.swift").read_text()
settings = (tabs / "SettingsTabView.swift").read_text()
downloads = (tabs / "SavedDownloadsTabView.swift").read_text()


def section(start, end):
    return swift.split(start, 1)[1].split(end, 1)[0]


feed = section("private final class PricoveryFeedModel", "private struct PricoveryArtwork")
tapes = section("private struct PricoveryFeedView", "private struct PricoveryProgress")
explore = section("private struct PricoveryExplore: View", "private struct PricoveryInterestVisit")
browser = section("private struct PricoveryBrowserView", "private struct PricoveryWebSurface")
options = section("private struct DiscoverOptions", "final class PricoveryBookmarks")
library = section("struct PricoveryBookmarkList", "private struct PricoveryReplay")


class Connections(unittest.TestCase):
    def includes(self, part, *required):
        self.assertEqual([x for x in required if x not in part], [])

    def test_Q1_identity(self):
        key = section("var stableKey:", "func allowsPlayback")
        self.includes(key, "postLink", "galleryID", '"token"', '"signature"', '"x-amz-"')
        self.includes(feed, "stableIDs.contains(key)", "stableIDs.insert(key)", "child.galleryID = clip.galleryID ?? clip.id")

    def test_Q2_single_catalog(self):
        self.includes(tapes, "ForEach(model.pages)", ".scrollPosition(id: $model.selected)")
        self.includes(feed, "return Array(clips.dropFirst(index)) + pending", "guard players[clip.id] != nil || images[clip.id] != nil")
        self.assertFalse("WKWebView(" in tapes)

    def test_Q3_explicit_choice(self):
        jump = section("func jump(_ id:", "func stateLabel")
        self.assertLess(jump.index("selectedByUser = id"), jump.index("activate(id)"))
        self.includes(options, "model.jump(item.id)", "model.stateLabel(item)")
        self.includes(feed, "selectedByUser != id", "self.selected != head.id", "queue.readyFirst", "queue.deferred")

    def test_Q4_bounded_multisite(self):
        self.includes(feed, "withTaskGroup(", "min(3,urls.count)", "refills.count < limit", "cancelRefill(owner)",
                      "self.refills[url]?.id == stamp", "guard await acquireFeedPython()", "defer { Self.pythonBusy = false }")

    def test_Q5_mix(self):
        self.includes(section("private func mixed(", "private static var pythonBusy"),
                      "siteWeights", "learnedTags", "viewerSiteCounts", "isMultiple(of:4)", "Double.random", "popFirst()")
        self.assertFalse("clips =" in section("func feedback(", "func movedForward("))

    def test_Q6_real_buffer_signals(self):
        self.includes(section("private enum PlaybackPolicy", "private struct ShortDestination"),
                      "ahead = 4", "bufferSeconds = 5.0", "watched >= 2.5","sustainedBufferSeconds = 30.0")
        self.includes(feed, "loadedTimeRanges", "PlaybackPolicy.depth(", "PlaybackPolicy.watchCredit(",
                      "buffer.ready.count", "PlaybackPolicy.sustainedBufferSeconds")

    def test_Q7_seen(self):
        self.includes(tapes, ".refreshable", "model.refreshFromTop", "model.includeSeen()")
        self.includes(feed, "library?.recent(key:key,profile:profileID)", "observed.insert(clip.id)", "guard !replaying")
        self.assertFalse("markViewed(" in section("private func pump()", "@Published var waitingID"))

    def test_Q8_recovery(self):
        self.includes(feed,"All sources are off", "No new posts", "retryListing(", "scrubbingID = nil", "pressureTask?.cancel()")
        self.includes(options,"Retry this site","info.status")
        self.includes(tapes,".updating($draggingFeed)",".onChange(of:draggingFeed)")

    def test_Q9_return_state(self):
        self.includes(feed, "resumePaused = pausedID","self.seekStamp == stamp", "self.generation == token")
        self.includes(explore, ".scrollPosition(", "model.exploreQuery")
        self.includes(tapes, "model.setEnabled(false)", ".onChange(of: phase)")

    def test_S1_sources(self):
        self.includes(options,"model.setSourceEnabled", "model.moveSources", "model.removeSource", "model.restoreSource")
        self.includes(feed,"disabled.contains(owner)", "filter(\\.isEnabled)")

    def test_S2_startup(self):
        init = section("let legacy = loaded.count", "loadExclusions()")
        self.assertLess(init.index("== saved"), init.index("== last"))
        self.includes(init,"startup != nil", "?? legacy")
        self.assertFalse("youtube.com" in feed)

    def test_S3_legacy_read_and_lesson_write_are_separate(self):
        method = section("private static func methodKey(", "private static func scopedPairMethodKey(")
        self.includes(method, "host", "fingerprint(path)")
        self.assertFalse("profile.uuidString" in method or ".query" in method)
        scoped_pair = section("private static func scopedPairMethodKey(", "static func clearScopedPair(")
        self.includes(scoped_pair, "profile.uuidString", "fingerprint(entry.absoluteString)")
        self.includes(swift, "prefs.set(bytes,forKey:sourceKey)", "result.continuation?.clearPrivateMediaEvidence()")
        self.includes(swift,"let method = Method(media:value.media,previewMode:value.previewMode,continuation:value.continuation)", "site.hidden = value.hidden")
        self.includes(browser, "publishMethod:false", "findStreams(.playing,entry:entry,draft:rules,session:teachWithSession)")
        self.includes(browser, "feedModel.commitVerifiedTeaching(entry:clean,profile:profileID", "profileID == feedModel.profileID")
        self.includes(swift,"SitePrivacy.writeLesson([entry],profile:profile", "SitePrivacy.save(rules,entry,profile)", "applyReviewedInstallation(finalPlan")

    def test_S4_teaching(self):
        confirm = section("private func confirmPick()", "var body: some View")
        self.assertLess(confirm.index("await previewSelection"), confirm.index("SitePrivacy.save("))
        self.includes(confirm, "matchCount", "live.contains", "token == pickToken","current == web.url")
        self.includes(browser,"result.items.filter(n=>n.taught===true)", "teachingMode", "pickLevel")

    def test_S5_continuation(self):
        self.includes(feed,"scanner.takeOver(", "isSessionEnabled(origin)", "await scanner.begin(page", "scanner.more(")
        self.includes(browser,"sessionAllowed(page)", "live:keep ? web : nil")
        handoff=section("func startBrowserFeed(", "func setEnabled(")
        self.includes(handoff, "rememberLesson(request.page", "await self.scanSavedFeed", 'hits.insert($0.id+"|"+$0.stableKey)', "acceptFeedResults(")
        self.assertNotIn("PricoveryClip",section("private struct BrowserFeed {", "private final class PricoveryFeedModel"))
        self.assertNotIn("singleSelection",swift)
        self.assertNotIn("deliver([clip]",browser)
        self.includes(browser,"Find streams", "Hide Distracting Items", "requestPlay(web,page:current", "report.record(")
        self.includes(library, ".refreshable", "feed.refreshPreviews(first:entries)", "store.previewRequest", "store.refreshCollections()")
        tab = (Path(__file__).resolve().parents[2] / "Palladium/Views/Tabs/SavedDownloadsTabView.swift").read_text()
        self.assertIn("bookmarks.refreshCollections()",tab)
        self.includes(feed,"captureFirstFrame(","AVPlayerItemVideoOutput","epoch(profile) == epoch","library.collections.history")
        self.assertNotIn("resetFeed()", handoff)
        self.includes(handoff, "applyConfirmedLink", "cancelRefill(owner)")
        self.includes(feed,"matches.count == 1", "Self.matchesPreview(clip,with:candidate)", "clip.accountSource == owner")
        self.includes(swift,"await advancePage(", "stagnant >= 6", "offerDirect(result)", "await remember(")

    def test_R5_refill_and_resume(self):
        save = section("private func scanSavedFeed(", "func acceptFeedResults(")
        self.includes(save, "newAdmissions() < FeedRefillWindow.initialGoal", "armExtractor(owner)", "scanner.seed([request.reviewed.focus]")
        self.assertNotIn("hits.count < PlaybackPolicy.ahead", save)
        self.assertLess(save.index("publish(request.reviewed.rows)"),save.index("let beforeRescan"))
        self.includes(feed,"playlistOnly:true", "extractorTurn.contains(source)", "pageOffsets[owner] = 0",
                      "if !gated {", "taughtFeed != true || PricoveryProfilePolicy.playlist(entry) { armExtractor(url) }", "self.lastPlaylist[url]", "self.extractorTurn.remove(url)")
        self.includes(swift,"if !playlistOnly && offset == 0 && learned && !playlist", "await Self.advanceAction(web,plan:step)",
                      "if playlist(first) { return first }", "PythonFlowRunner.pricoveryRecognize(")
        self.assertNotIn("if known.count >= 1200", swift)
        self.assertNotIn("visited.count < 16", swift)

    def test_R5_thumb_lesson_applies_to_siblings(self):
        self.includes(feed, "teachThumbnail(clip,video:copy,actual:asset.url)", "recordManualPairs([pair]", "retryListing(owner)")
        self.includes(swift, "recordVerifiedThumbnailGroup(post:post,group:group)", "proposal.subjects.count >= 2")
        self.includes(swift, "listing.continuation = plan", "var thumbnailGroup: String?", "site.hidden = value.hidden",
                      "let playlist = PricoveryProfilePolicy.playlist(entryURL(url))", '"list","playlist","playlist_id"')

    def test_review_before_write(self):
        review = section("private struct PricoveryFeedReview:", "private struct PricoveryBrowserView:")
        self.includes(review, "VideoPlayer(player:motion.player)", "result == .video", "clip.allowsPlayback(asset.url)",
                      "if payload != nil", "checked == row.id", "!ignored.contains(row.id)", "canSave || (purpose == .teach && !pairs.isEmpty)", "openPairStage()", "save(.teach,pairs:pairs)",
                      "motion.detach()", "report.samples.filter", "failed.contains", "Exclude ad or avatar")
        self.assertNotIn("SitePrivacy.save(",review)
        scan = section("private func findStreams(_ mode:", "private struct PricoveryWebSurface:")
        self.includes(scan, "report.record(", "if report.total > 0 { showReview = true }",
                      "mode == .automatic ? 4 : 1", "if mode == .automatic && !attempted",
                      "if finishManual", "web.isLoading", "id == searchID", "current == web.url")
        for key in ["SitePrivacy.save(", "onCollect(", ".rememberLesson(", "setTryPlay("]:
            self.assertNotIn(key,scan)
        self.assertEqual(browser.count("onCollect("),1)
        self.assertEqual(browser.count("approved = BrowserFeed("),1)
        add = browser.split("if purpose == .add {",1)[1].split("let original",1)[0].split("return nil",1)[0]
        self.includes(add, "feedModel.addTrial(", "profileID == feedModel.profileID")
        self.assertNotIn("SitePrivacy.save(",add)
        self.assertNotIn("rememberLesson(",add)
        self.includes(browser,"report.id == survey?.id", "onDismiss:leaveReview", "if let batch = approved",
                      "Follow my taps and swipes", "Playing now", "web.goBack()", "report.entry", "Date.distantFuture")
        self.assertNotIn("requestFeedScan(",browser)
        self.assertNotIn("SitePrivacy.save(",section("private func keepVerified(", "private var trialBar:"))
        self.assertNotIn("SitePrivacy.save(",section("private func actOnEvidence(", "private func evidenceRow("))

    def test_review_handoff(self):
        install = section("func prepareReviewedInstallation(", "func startBrowserFeed(")
        preflight = section("func canInstallReviewed(", "func prepareReviewedInstallation(")
        self.includes(preflight, "player.currentItem?.status == .readyToPlay", "item.allowsPlayback(actual)", "batch.image != nil")
        self.includes(install, "canInstallReviewed(batch,owner:owner,requireEnabled:requireEnabled)", "clip.accountSource == origin", "batch.replace && !matched", "item.galleryID = current.id",
                      "return first == second",
                      "players[item.id] = player", "releaseTeachingReservations(", "pending.removeAll", "jump(item.id)", "batch.ignored")
        start = section("func startBrowserFeed(", "func setEnabled(")
        self.assertLess(start.index("installReviewed("), start.index("await self.scanSavedFeed"))
        self.assertLess(start.index("publish(request.reviewed.rows)"),start.index("await scanner.begin"))
        self.includes(start,"profileID == request.profile",'hits.insert(request.reviewed.focus.id+"|"+request.reviewed.focus.stableKey)',
                      "request.useSession && isSessionEnabled(origin)", "scanner.more(")
        self.assertNotIn("resetFeed()",install)
        self.assertNotIn("Codable",section("private struct ReviewedFeed", "private struct BrowserFeed"))

    def test_S6_picker(self):
        self.includes(browser,"targetLayer", "layerTotal", "samePosition(", "temporaryHide", "Confirm block", "Undo")
        self.assertLess(browser.index("if !media && temporaryHide"),browser.index("publishMethod:false"))

    def test_S7_prompt_handling(self):
        self.includes(swift,"status == 2 && inspecting(url,profile)", "guard status != 3", "onGate(); return nil")
        self.includes(browser, "inspect(prompt:true)", "SitePrivacy.setInspect(", "SitePrivacy.key(displayedURL,profileID)")

    def test_S8_diagnostics(self):
        self.includes(settings, "ConsoleTabView(logStore:logs)")
        self.includes(console, 'Pricovery-Build-11-Diagnostics.json', '"consoleCounts": counts', '"events": events')
        self.assertFalse("entry.text" in console.split("let payload: [String: Any] =")[-1])
        self.includes(options,"n[.seenBefore", "n[.imageSize", "n[.noMovement", "n[.playable")

    def test_M1_preview_resolution(self):
        self.includes(tapes,"model.canCorrect", "model.changeInterpretation", "model.teach(clip,as:.thumbnail)")
        self.includes(feed,"copy.previewURLs", "clip.allowsPlayback", "copy.creator = clip.creator")
        self.includes(swift,"offerDirect(snapshot)", "start.recheck")

    def test_M2_image_decoding(self):
        images = section("private func loadImage(", "private func resolve(_ clip:")
        self.includes(images, "image/gif", "image/webp", "image/jpeg", "UIImage(data:", "imageDecode", "imageSize", "imageAuth")
        self.includes(feed,"config.httpShouldSetCookies = false", "config.httpCookieStorage = nil")

    def test_M3_carousel(self):
        self.includes(feed, "child.galleryID = clip.galleryID ?? clip.id", "child.child = n", "isExcluded(gallery[n])")
        self.includes(tapes,"model.selectChild(", "clip.formatName", "clip.gallery")
        self.includes(swift, "post:identityClip.postLink,child:clip.child")

    def test_M4_immersive(self):
        self.includes(tapes,"showFullScreen(true)", "model.hold(", "MagnificationGesture", "model.togglePlayback", "keepTimeline", "reduceMotion")
        self.includes(swift,".accessibilityAction(.escape)", "peekAction", "holdAction")

    def test_M5_seek(self):
        self.includes(tapes, "model.beginScrub", "model.finishScrub","model.warmSeek")
        self.includes(section("private struct PricoveryProgress", "private struct PricoveryPlayerSurface"),
                      "seekableTimeRanges", "loadedTimeRanges", "cancelAllCGImageGeneration", ".onChange(of:dragging)")
        self.includes(feed, "player.seek.ms", "resumeScrub = player.rate > 0", "self.players[id] === player")

    def test_M6_details(self):
        # Details are now inline, using the same normalized source metadata.
        self.includes(tapes, "expandedDescriptionID", "Expand description", "Collapse description", 'help:"Open original site"', "model.openOriginal(clip,owner:owner)",
                      "clip.displayCaption", "clip.displayTitle", "clip.creator", "model.routeSummary(clip)", "clip.displayTopics")
        self.includes(swift, "var displayCaption: String?", "PricoveryDisplayMetadata.caption")
        self.assertNotIn("panel = .details", tapes)

    def test_N1_navigation(self):
        self.assertEqual(re.findall(r'\.tag\(AppTab\.(\w+)\)',swift), ['discover','explore','download','downloads','settings'])
        self.includes(settings,'PricoveryPreferences()', 'ConsoleTabView(logStore:logs)')
        self.assertFalse('Toggle("Prefer vertical' in swift)

    def test_N2_controls(self):
        self.includes(tapes, 'Button("Profiles", systemImage: "person.2")', 'Button("Source controls",systemImage:"slider.horizontal.3")', 'panel = .profiles',
                      'bookmarkAction(clip)', 'more(clip)', 'model.block(clip,domain:false)', 'model.feedback(clip', 'showFullScreen(true)')
        self.includes(tapes,'Menu("Correct media"', 'Button("Queue"', 'Download media', 'ellipsis')

    def test_N3_preview_only(self):
        self.assertEqual(explore.count("GridItem("),2)
        visible = explore.split("private func tile(_ clip:",1)[1].split(".accessibilityLabel(",1)[0]
        self.assertIsNone(re.search(r'\b(Text|Label|Capsule)\(',visible))
        self.includes(explore,"play(clip.id,results)","PricoveryLoadedSearch.Query", "PricoveryArtwork")
        self.assertFalse("navigationTitle(" in explore or "URLSession" in explore)

    def test_N4_feedback_scope(self):
        self.includes(feed, "library.setLike", "avoid", "isExcluded(clip)", "skipLive", "func unblock", "filtersKey")
        self.includes(options,"model.toggleLess(", "model.setSkipLive(", "model.unblock(",
                      "model.directoryRule(", "model.blockDirectory(")
        self.includes(feed, "percentEncodedPath", "directoryKeys", "directory.v1.", "self.exclusions")

    def test_N5_topics(self):
        self.includes(section("private struct PricoveryClip:", "private struct PricoveryRanker"),
                      'word.contains("_")', 'tag != author', 'siteWords', 'default site keywords')
        self.includes(feed,"PricoveryProfilePolicy.cleanLegacy", "clearLearnedInterests", "addInterest")

    def test_L1_profile_switch(self):
        switch = section("func selectProfile(", "func createProfile(")
        self.assertLess(switch.index("resetFeed()"),switch.index("profileID = id"))
        self.includes(switch,"exploreQuery =","exploreSearchOpen = false","readChoices()","loadExclusions()")
        self.includes(feed,"artworkCache.removeAllObjects()", "owner == profileID, stamp == generation")
        self.includes(library,".onChange(of:store.owner,initial:true)","position.owner != owner","replay=nil")

    def test_L2_history_and_lists(self):
        history = library.split('if section == "History" {')[1].split('} else {')[0]
        self.assertNotIn("replay =", history)
        self.includes(history, ".swipeActions", "store.removeHistory")
        self.includes(swift, "guard owner == entry.owner")
        self.includes(library, 'store.place(', 'store.move(', 'store.remove(', 'store.collections.likes')
        self.includes(downloads,'PricoveryBookmarkList(onPlayLiked:onPlayLiked,position:$position)', 'SavedDownloadScanner.topLevelItems')

    def test_L3_separate_replay(self):
        self.includes(section("private struct PricoveryReplay:", "private struct ReplaySoundControl"),"PricoveryFeedModel()", "player.replay(entry)", "player.retrySavedResource(entry)")
        self.includes(tapes, "model.captureDownload(clip,authority:authority)", "onDownload(url.absoluteString,captured.image,captured.identity")
        self.assertFalse("onDownload(clip.sourceURL)" in swift)
        self.assertGreaterEqual(swift.count('options:.mappedIfSafe) == bytes'),2)
        recovered=section("static func refreshedResource(", "func retrySavedResource(")
        self.includes(recovered, "row.gallery", "stableKey == target", "child.url != entry.target", "matches.count == 1")
        self.includes(feed, "profileID == entry.owner", "owner?.useSession == true")


    def test_L4_upgrade(self):
        self.includes(swift, "var enabled: Bool? = nil", "enabled ?? true", "pricovery.profiles.v1", "Self.postIdentity(clip)", "Self.sameAsset(")
        self.includes(settings,"settingsRow(title:\"Console\"")
        self.assertIn('"APP_BUILD": "28"',(root/"Palladium.xcodeproj/project.xcproj").read_text())
        self.assertIn("APP_BUILD = 28;",(root/"Xcode26/project.pbxproj").read_text())
