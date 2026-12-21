"""FR-PRC-017 release-status consistency artifacts and contradiction gate tests."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts" / "check_state.py"


def run_check(root: Path):
    return subprocess.run(
        [sys.executable, str(SCRIPT), "--root", str(root)],
        cwd=ROOT,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )


def write_release_files(root: Path, status: str, release: str = "1.0.0"):
    (root / "README.md").write_text(
        f"# Demo\n\n**Release status:** `{status}`\n", encoding="utf-8")
    (root / "BOARD.md").write_text(
        f"# Board\n\n- Release status: `{status}`\n", encoding="utf-8")
    section = "Unreleased" if status != "released" else release
    (root / "CHANGELOG.md").write_text(
        f"# Changelog\n\n## [{section}]\n\n- entry\n", encoding="utf-8")


def base_state(status: str, release: str = "1.0.0"):
    return {
        "phase": 5,
        "current_feature": "release-1.0.0",
        "phase_status": "in_progress",
        "release": release,
        "release_status": status,
        "deployment_status": "not_deployed",
        "next_action": "test",
        "repository": {"url": "https://example.invalid/demo"},
        "branch": "main",
    }


class ReleaseStatusConsistencyTest(unittest.TestCase):
    def _root(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        (root / "specs").mkdir()
        return root

    def test_current_repo_artifacts_agree_with_release_state(self):
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        status = state["release_status"]
        self.assertIn(status, {"unreleased", "candidate", "released"})
        for name in ("README.md", "BOARD.md", "CHANGELOG.md"):
            self.assertTrue((ROOT / name).exists(), f"missing {name}")
        proc = run_check(ROOT)
        self.assertEqual(proc.returncode, 0, proc.stderr or proc.stdout)
        self.assertIn("state OK", proc.stdout)
        tag = subprocess.run(
            ["git", "tag", "--list", "v1.0.0"], cwd=ROOT, capture_output=True, text=True
        ).stdout.strip()
        if status == "released":
            self.assertEqual(state["release"], "1.0.0")
            self.assertEqual((ROOT / "VERSION").read_text(encoding="utf-8").strip(), "1.0.0")
            self.assertEqual(tag, "v1.0.0")
            self.assertIn("## [1.0.0]", (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"))
        else:
            self.assertEqual(tag, "")

    def test_unreleased_contradictions_block(self):
        root = self._root()
        write_release_files(root, "unreleased")
        (root / "specs" / "state.json").write_text(
            json.dumps(base_state("unreleased")), encoding="utf-8")
        self.assertEqual(run_check(root).returncode, 0)

        (root / "README.md").write_text(
            "# Demo\n\n**Release status:** `released`\n", encoding="utf-8")
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("README.md Release status", proc.stderr)
        write_release_files(root, "unreleased")

        (root / "CHANGELOG.md").write_text(
            "# Changelog\n\n## [Unreleased]\n\n## [1.0.0]\n", encoding="utf-8")
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("CHANGELOG has [1.0.0] section", proc.stderr)
        write_release_files(root, "unreleased")

        (root / "VERSION").write_text("1.0.0\n", encoding="utf-8")
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("VERSION file claims 1.0.0", proc.stderr)
        (root / "VERSION").unlink()

        (root / "BOARD.md").unlink()
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("BOARD.md missing", proc.stderr)

    def test_released_state_requires_matching_version_and_board(self):
        root = self._root()
        write_release_files(root, "released")
        (root / "specs" / "state.json").write_text(
            json.dumps(base_state("released")), encoding="utf-8")
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("VERSION file missing", proc.stderr)
        (root / "VERSION").write_text("1.0.0\n", encoding="utf-8")
        self.assertEqual(run_check(root).returncode, 0)
        (root / "BOARD.md").write_text(
            "# Board\n\n- Release status: `unreleased`\n", encoding="utf-8")
        proc = run_check(root)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("BOARD.md Release status", proc.stderr)


if __name__ == "__main__":
    unittest.main()
