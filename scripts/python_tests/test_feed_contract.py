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
        actions = source.split("private func saveAction(")[1].split("private func overlay(")[0]
        self.assertIn('.confirmationDialog("Save media"', actions)
        bookmark, download = actions.split('Button("Download media")')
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

