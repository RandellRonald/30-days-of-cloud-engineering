import tempfile
import unittest
from pathlib import Path

from scripts.check_markdown import check_document


class MarkdownChecks(unittest.TestCase):
    def setUp(self):
        self.tempdir = tempfile.TemporaryDirectory()
        self.addCleanup(self.tempdir.cleanup)
        self.root = Path(self.tempdir.name).resolve()

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
        return path

    def test_relative_file_and_duplicate_heading_anchors(self):
        self.write("docs/topic.md", "# Topic\n## Checks\n## Checks\n")
        source = self.write("README.md", "[Guide](docs/topic.md#checks-1)\n[Self](#start)\n# Start\n")
        self.assertEqual(check_document(source, self.root), [])

    def test_ignores_fenced_and_inline_code_and_external_links(self):
        fence = chr(96) * 3
        inline = chr(96)
        source = self.write(
            "README.md",
            f"{fence}bash\n[missing](not-real.md)\n{fence}\n"
            f"{inline}[missing](also-not-real.md){inline}\n[External](https://example.com)\n",
        )
        self.assertEqual(check_document(source, self.root), [])

    def test_reports_missing_target_and_anchor(self):
        self.write("docs/topic.md", "# Overview\n")
        source = self.write(
            "README.md", "[Missing](no.md)\n[Bad anchor](docs/topic.md#absent)\n"
        )
        errors = check_document(source, self.root)
        self.assertEqual(len(errors), 2)
        self.assertIn("missing local target", errors[0])
        self.assertIn("missing Markdown anchor", errors[1])

    def test_rejects_link_escaping_root(self):
        source = self.write("README.md", "[Outside](../outside.md)\n")
        self.assertIn("link escapes repository", check_document(source, self.root)[0])

    def test_reports_unterminated_fence(self):
        source = self.write("README.md", chr(96) * 3 + "bash\nls\n")
        self.assertIn("unterminated code fence", check_document(source, self.root)[0])


if __name__ == "__main__":
    unittest.main()
