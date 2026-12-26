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
