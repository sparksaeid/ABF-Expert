"""Process gates for Phase 0 toolchain evidence and repository invariants.

Covers FR-PRC-004, FR-PRC-005, FR-PRC-006, FR-PRC-007:
graph-first toolchain evidence/STOP rule, MQL5 parser limitation, REA EX5 limitation,
plus mechanical phase-0 gates (source hash, constitution mirror, traceability, state,
redaction tree and small Spec Kit files).
"""
import csv
import hashlib
import importlib.util
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def run_script(name, *args):
    return subprocess.run(
        [sys.executable, str(ROOT / "scripts" / name), *args],
        cwd=ROOT,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )


class Phase0ProcessGatesTest(unittest.TestCase):
    def test_source_and_state_are_consistent(self):
        """FR-PRC-004: state records the archived source SHA-256 and project baseline."""
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        src = state["source"]
        digest = hashlib.sha256((ROOT / src["path"]).read_bytes()).hexdigest()
        self.assertEqual(digest, src["sha256"])
        self.assertEqual(state["repository"]["url"], "https://github.com/sparksaeid/ABF-Expert")
        self.assertIn(state["release_status"], {"unreleased", "candidate", "released"})

    def test_archive_and_constitution_mirror_match(self):
        """FR-PRC-010: archived SRS is byte-identical with recorded SHA-256 and constitution mirror generated."""
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        archive = (ROOT / "docs" / "source" / "SRS.md").read_bytes()
        product = (ROOT / "docs" / "product" / "SRS.md").read_bytes()
        self.assertEqual(archive, product)
        self.assertEqual(hashlib.sha256(archive).hexdigest(), state["source"]["sha256"])
        constitution = (ROOT / "docs" / "constitution.md").read_text(encoding="utf-8")
        for principle in ("Evidence before parity", "STOP RULE", "No self-certification", "Smallest complete change"):
            self.assertIn(principle, constitution)
        self.assertEqual(run_script("sync_constitution.py", "--check").returncode, 0)

    def test_toolchain_evidence_records_graph_and_rea_limits(self):
        """FR-PRC-005/006/007: evidence records project/freshness/coverage and STOP/REA limits."""
        text = (ROOT / "docs" / "verification" / "phase0.md").read_text(encoding="utf-8")
        for needle in (
            "abf-expert",
            "indexed_at",
            "generation_matches",
            "check_index_coverage",
            "excluded",
            "MQL5 parser",
            "STOP rule",
            "REA was not invoked",
            "unsupported",
        ):
            self.assertIn(needle, text)

    def test_constitution_traceability_state_and_redaction_gates(self):
        """FR-PRC-012, FR-PRC-015: mechanical lifecycle gates pass locally and match CI commands."""
        for name, args in (
            ("sync_constitution.py", ("--check",)),
            ("check_traceability.py", ("--check",)),
            ("check_state.py", ()),
            ("check_redaction.py", ("--tree",)),
        ):
            proc = run_script(name, *args)
            self.assertEqual(proc.returncode, 0, f"{name} failed: {proc.stderr or proc.stdout}")

    def test_spec_kit_feature_files_are_small(self):
        """FR-PRC-003, FR-PRC-011: keep feature files small, one concern per file and requirement-linked."""
        specs = ROOT / "specs"
        feature_dirs = sorted(p for p in specs.iterdir() if p.is_dir())
        self.assertEqual(len(feature_dirs), 21)
        for folder in feature_dirs:
            for leaf in ("spec.md", "plan.md", "tasks.md"):
                path = folder / leaf
                self.assertTrue(path.exists(), f"missing {path}")
                lines = path.read_text(encoding="utf-8").splitlines()
                self.assertLessEqual(len(lines), 150, f"{path} has {len(lines)} lines")

    def test_ci_runs_full_traceability_state_fixture_gates(self):
        """FR-TST-001, FR-TST-004, OPS-002: every PR runs traceability, state, fixture and security gates."""
        ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
        for needle in ("sync_constitution.py --check", "check_traceability.py --check", "check_state.py",
                       "check_redaction.py --tree", "run_fixture_diff.py --self-test",
                       "run_fixture_diff.py --all", "check_source_policy.py", "tests/pure", "tests/process"):
            self.assertIn(needle, ci)

    def test_metaeditor_compile_gate_script_recorded(self):
        """OPS-001: compile gate script requires 0 errors / 0 warnings and documents runner limits."""
        script = (ROOT / "scripts" / "compile_mql5.ps1").read_text(encoding="utf-8")
        for needle in ("METAEDITOR", "metaeditor64.exe", "Result:", "errors", "warnings", "exit 1"):
            self.assertIn(needle, script)
        ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
        self.assertIn("compile_mql5.ps1", ci)
        phase1 = (ROOT / "docs" / "verification" / "phase1.md").read_text(encoding="utf-8")
        self.assertIn("0 errors, 0 warnings", phase1)

    def test_redaction_tree_and_history_gate_evidence(self):
        """SEC-001, SEC-003: tree scan is clean; history reports only owner-accepted deviations; scanner covers images and both path slash forms."""
        tree = run_script("check_redaction.py", "--tree")
        self.assertEqual(tree.returncode, 0, tree.stderr)
        self.assertIn("redaction tree files scanned:", tree.stdout)
        history = run_script("check_redaction.py", "--history")
        self.assertNotEqual(history.returncode, 0)
        for needle in ("license-text", "machine-path", "historical-image",
                       "1b1c4e5", "422e94e", "61a665f", "52a8625", "fd2759d"):
            self.assertIn(needle, history.stderr)
        spec = importlib.util.spec_from_file_location(
            "check_redaction_under_test", ROOT / "scripts" / "check_redaction.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        machine_path = dict(mod.RULES)["machine-path"]
        drive_slash = "D" + ":/local/path"
        drive_backslash = "C" + ":" + chr(92) + "Users" + chr(92) + "sample" + chr(92) + "file"
        self.assertTrue(machine_path.search(drive_slash))
        self.assertTrue(machine_path.search(drive_backslash))
        self.assertFalse(machine_path.search("https://example.invalid/path"))
        manifest = ROOT / "docs" / "verification" / "evidence" / "redaction-image-manifest.tsv"
        with manifest.open(encoding="utf-8", newline="") as fh:
            rows = list(csv.DictReader(fh, delimiter="\t"))
        tracked_images = subprocess.run(
            ["git", "ls-files", "*.png", "*.jpg", "*.jpeg", "*.gif", "*.bmp", "*.webp"],
            cwd=ROOT, capture_output=True, text=True, check=True,
        ).stdout.split()
        self.assertEqual({r["file"] for r in rows}, set(tracked_images))
        self.assertTrue(all(r["review"].startswith("reviewed-") for r in rows))
        open_q = (ROOT / "docs" / "open-questions.md").read_text(encoding="utf-8")
        for needle in ("Q-004", "Q-005", "accepted deviation"):
            self.assertIn(needle, open_q)
        phase0 = (ROOT / "docs" / "verification" / "phase0.md").read_text(encoding="utf-8")
        self.assertIn("gitleaks", phase0.lower())
        self.assertIn("0 leaks", phase0.lower())

    def test_live_smoke_protocol_and_tester_limitation(self):
        """FR-TST-003: live smoke protocol and R-09 Strategy Tester limitation are recorded."""
        doc = (ROOT / "docs" / "verification" / "live-smoke-protocol.md").read_text(encoding="utf-8")
        for needle in ("owner", "0.01–0.04", "990011", "before/after", "cleanup", "screenshot",
                       "Strategy Tester", "NOT AVAILABLE IN STRATEGY TESTER", "LICENSE INACTIVE", "R-09"):
            self.assertIn(needle, doc)
        phase0 = (ROOT / "docs" / "verification" / "phase0.md").read_text(encoding="utf-8")
        self.assertIn("live-smoke-protocol.md", phase0)

    def test_architecture_and_budget_assumptions_recorded(self):
        """NFR-001, NFR-002: D-09 module layout and D-11 budgets recorded as assumed safe defaults."""
        adr = (ROOT / "docs" / "adr" / "0002-module-layout.md").read_text(encoding="utf-8")
        for needle in ("D-09", "D-11", "<300", "200 ms", "1 s", "ratification", "pure"):
            self.assertIn(needle, adr)
        open_q = (ROOT / "docs" / "open-questions.md").read_text(encoding="utf-8")
        self.assertIn("docs/adr/0002-module-layout.md", open_q)
        self.assertIn("Q-001", open_q)
        self.assertIn("Q-002", open_q)

    def test_tier_ponytail_and_antifabrication_rules_recorded(self):
        """FR-PRC-001, FR-PRC-002, FR-PRC-003, FR-PRC-008, FR-PRC-009: process rules are canonical."""
        constitution = (ROOT / "docs" / "constitution.md").read_text(encoding="utf-8")
        agents = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
        for needle in ("Tier 3", "Smallest complete change", "shortcut:", "`OPEN`", "unsupported by REA"):
            self.assertIn(needle, constitution)
        for needle in ("T0–T3", "Ponytail", "Anti-fabrication", "REA", "FR-PRC-009"):
            self.assertIn(needle, agents)

    def test_git_github_and_status_consistency_evidence(self):
        """FR-PRC-013, FR-PRC-014, FR-PRC-015, FR-PRC-017: git/PR/CI and status record are consistent."""
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        evidence = state["evidence"]
        self.assertEqual(state["repository"]["default_branch"], "main")
        self.assertIn(state["release_status"], {"unreleased", "candidate", "released"})
        self.assertEqual(evidence.get("merge_commit"), "2c8061d")
        self.assertIn("/pull/1", evidence.get("pr", ""))
        self.assertIn("actions/runs/49734757150", evidence.get("main_ci_run", ""))
        agents = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
        for needle in ("Conventional Commit", "PR + green CI", "Force-push", "status"):
            self.assertIn(needle.lower(), agents.lower())
        verification = (ROOT / "docs" / "verification" / "phase0.md").read_text(encoding="utf-8")
        self.assertIn("merged", verification.lower())
        release_tag = f"v{state['release']}"
        tags = subprocess.run(["git", "tag", "--list", release_tag], cwd=ROOT, capture_output=True, text=True)
        tag_names = tags.stdout.split()
        if state["release_status"] == "released":
            self.assertIn(release_tag, tag_names)
        else:
            self.assertNotIn(release_tag, tag_names)

    def test_spec_kit_scaffold_and_ci_wiring(self):
        """FR-PRC-011, FR-PRC-012, FR-PRC-015: Spec Kit scaffold, AGENTS and CI wiring exist."""
        for rel in ("AGENTS.md", ".specify/integration.json", ".specify/memory/constitution.md",
                    ".specify/templates/spec-template.md", ".specify/templates/tasks-template.md"):
            self.assertTrue((ROOT / rel).exists(), f"missing {rel}")
        ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
        for command in ("sync_constitution.py", "check_traceability.py", "check_state.py",
                        "check_redaction.py", "tests/process"):
            self.assertIn(command, ci)

    def test_phase0_process_audit_recorded(self):
        """FR-PRC-001, FR-PRC-002, FR-PRC-004, FR-PRC-012, FR-PRC-016, FR-PRC-020: Phase 0 audit evidence."""
        verification = (ROOT / "docs" / "verification" / "phase0.md").read_text(encoding="utf-8")
        for needle in ("Tier: T3", "Codebase Memory evidence", "REA record", "redaction", "Not tested / limitations",
                       "Independent verification"):
            self.assertIn(needle.lower(), verification.lower())
        state = json.loads((ROOT / "specs" / "state.json").read_text(encoding="utf-8"))
        self.assertIn(state["release_status"], {"unreleased", "candidate", "released"})
        self.assertIn("public_visibility", state["owner_decisions"])
        self.assertIn("history_redaction_deviation", state["owner_decisions"])
        open_q = (ROOT / "docs" / "open-questions.md").read_text(encoding="utf-8")
        self.assertIn("Q-005", open_q)
        self.assertIn("Active `OPEN-nnn` / `ASM-nnn` blockers: none", open_q)

    def test_requirement_ids_map_once_to_spec_and_task(self):
        """FR-PRC-003, FR-PRC-010, FR-PRC-011: all 97 stable requirement IDs map to exactly one spec and at least one task."""
        specs = ROOT / "specs"
        req_def = re.compile(r"\*\*((?:FR(?:-[A-Z]+)?|NFR|SEC|OPS)-\d{1,4})\*\*")
        req_any = re.compile(r"\b((?:FR(?:-[A-Z]+)?|NFR|SEC|OPS)-\d{1,4})\b")
        definitions = {}
        for spec in sorted(specs.glob("*/spec.md")):
            for rid in req_def.findall(spec.read_text(encoding="utf-8")):
                definitions.setdefault(rid, []).append(spec.parent.name)
        self.assertEqual(len(definitions), 97)
        for rid, folders in definitions.items():
            self.assertEqual(len(folders), 1, f"{rid} defined in {folders}")
        task_reqs = {}
        for tf in sorted(specs.glob("*/tasks.md")):
            text = tf.read_text(encoding="utf-8")
            for line in text.splitlines():
                if "**requirements**" in line.lower():
                    for rid in req_any.findall(line):
                        task_reqs.setdefault(rid, set()).add(tf.parent.name)
        self.assertEqual(set(task_reqs), set(definitions))
        for rid, folders in task_reqs.items():
            self.assertTrue(folders, f"{rid} has no task")
        self.assertEqual(run_script("check_traceability.py", "--check").returncode, 0)


if __name__ == "__main__":
    unittest.main()
