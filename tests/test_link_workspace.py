"""Check migration of known workspace links without touching a real workspace."""

from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "link-workspace.sh"


class WorkspaceLinkTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def migrate(self):
        return subprocess.run(
            ["bash", "-c", 'source "$1"; migrate_old_links "$2" .github; '
             'link "$2" .github/.vscode-base .vscode; '
             'link "$2" .github/AGENTS-base.md AGENTS.md',
             "test", str(SCRIPT), str(self.root)],
            check=True, capture_output=True, text=True,
        )

    def test_migrates_known_links_and_is_idempotent(self):
        (self.root / ".vscode").mkdir()
        (self.root / ".vscode/extensions.json").symlink_to(
            "../.github/.vscode/extensions.json"
        )
        (self.root / "AGENTS.md").symlink_to(".github/AGENTS.md")
        (self.root / "ninegene.code-workspace").symlink_to(
            ".github/ninegene.code-workspace"
        )
        self.migrate()
        self.migrate()
        self.assertEqual((self.root / ".vscode").readlink(), Path(".github/.vscode-base"))
        self.assertEqual((self.root / "AGENTS.md").readlink(), Path(".github/AGENTS-base.md"))
        self.assertFalse((self.root / "ninegene.code-workspace").is_symlink())

    def test_preserves_user_owned_paths(self):
        (self.root / ".vscode").mkdir()
        (self.root / ".vscode/extensions.json").symlink_to(
            "../.github/.vscode/extensions.json"
        )
        (self.root / ".vscode/settings.json").write_text("{}")
        (self.root / "AGENTS.md").write_text("custom instructions")
        (self.root / "ninegene.code-workspace").write_text("custom workspace")
        result = self.migrate()
        self.assertIn("skipped", result.stderr)
        self.assertEqual((self.root / ".vscode/settings.json").read_text(), "{}")
        self.assertEqual(
            (self.root / ".vscode/extensions.json").readlink(),
            Path("../.github/.vscode-base/extensions.json"),
        )
        self.assertEqual((self.root / "AGENTS.md").read_text(), "custom instructions")
        self.assertEqual((self.root / "ninegene.code-workspace").read_text(), "custom workspace")


if __name__ == "__main__":
    unittest.main()
