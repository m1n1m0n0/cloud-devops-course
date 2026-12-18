import re
import unittest
from pathlib import Path

PAGE = Path(__file__).parent / "site" / "index.html"


class TestSite(unittest.TestCase):
    def test_page_shows_exactly_one_version(self):
        versions = re.findall(r"<p>Version: (\d+\.\d+)</p>", PAGE.read_text(encoding="utf-8"))
        self.assertEqual(len(versions), 1)


if __name__ == "__main__":
    unittest.main()
