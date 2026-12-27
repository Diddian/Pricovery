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

    def test_bookmarks_and_downloads_are_separate(self):
        actions = source.split("private func bookmarkAction(")[1].split("private func overlay(")[0]
        self.assertNotIn('.confirmationDialog("Save media"', actions)
        bookmark, download = actions.split('Button("Download media",')
        self.assertIn("bookmarks.add(", bookmark)
        self.assertNotIn("onDownload(", bookmark)
        self.assertIn("onDownload(url.absoluteString)", download)
        self.assertNotIn("onDownload(clip.sourceURL)", source)
        storage = source.split("final class PricoveryBookmarks:")[1].split("struct PricoveryBookmarkList")[0]
        self.assertIn(".completeFileProtection", storage)
        self.assertIn("owner == profile", storage)
        for forbidden in ("runDownloadFlow(", "URLSession.", "cookieFile", "SavedDownloadItem("):
            self.assertNotIn(forbidden, storage)

    def test_library_displays_both_collections(self):
        file = Path(__file__).resolve().parents[2] / "Palladium/Views/Tabs/SavedDownloadsTabView.swift"
        tab = file.read_text()
        self.assertIn("PricoveryBookmarkList()", tab)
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
        self.assertIn("model.jump(clip.id)",source)
        self.assertIn(".id(feed.profileID)",source)
        self.assertIn("items.first(where:", source)
        self.assertIn("entry.owner", source)
        self.assertIn("model.library = bookmarks", source)
        self.assertNotIn(".tag(AppTab.console)",source)
        self.assertNotIn("Toggle(\"Prefer vertical",source)

    def test_explore_shows_only_media_in_the_grid(self):
        explore = source.split('private struct PricoveryExplore: View {')[1].split('private struct PricoveryFeedView: View {')[0]
        tile = explore.split('private func tile(')[1].split('    var body: some View')[0]
        self.assertIn("PricoveryArtwork(", tile)
        self.assertIn("model.jump(clip.id)", tile)
        self.assertIn(".accessibilityLabel(", tile)
        for label in ("Text(", "Label(", "VStack(", "Capsule("):
            self.assertNotIn(label, tile.split(".accessibilityLabel(")[0])
        self.assertNotIn(".navigationTitle(", explore)
        self.assertNotIn("model.activeProfile.name", explore)
        self.assertIn("LazyVGrid(", explore)
        self.assertIn("model.exploreQuery", explore)
        self.assertIn("feed.exploreSearchOpen = true", source)
        self.assertIn("model.exploreSearchOpen", explore)
        self.assertIn("exploreSearchOpen = false",model)
