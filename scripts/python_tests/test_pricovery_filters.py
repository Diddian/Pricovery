import re
import unittest
from scripts.pricovery_filters import domains, rule


class FilterTests(unittest.TestCase):
    def test_domain_only(self):
        a,b = domains("0.0.0.0 bad.example # note\n0.0.0.0 localhost\n127.0.0.1 test.org\n0.0.0.0 .*\n0.0.0.0 BAD.example",
                      "||ads.example^\n||wrong.example/file\n||bad.example^$image\n||skip.example^$domain=example.org\n||track.example^$third-party\n||*.wild.example^\n##.ad\n||ads.example^")
        self.assertEqual(a, ["bad.example"])
        self.assertEqual(b, ["ads.example", "track.example"])

    def test_exceptions(self):
        self.assertEqual(domains("0.0.0.0 player.cdn.example",
            "||cdn.example^\n@@||player.cdn.example^$media"), ([], []))

    def test_boundaries(self):
        for children in (True, False):
            trigger = rule("ad.example", children)["trigger"]
            check = re.compile(trigger["url-filter"]).match
            self.assertTrue(check("https://ad.example/x"))
            self.assertEqual(bool(check("https://sub.ad.example:443/a")), children)
            self.assertFalse(check("https://ad.example.org/"))
            self.assertFalse(check("https://test.org/ad.example/"))
            self.assertFalse(check("https://notad.example/"))
            self.assertEqual(trigger["load-type"], ["third-party"])
