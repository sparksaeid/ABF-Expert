"""Input contract tests for the archived 88 reference inputs (FR-ENV-002; clone declares 87 after owner sound removal).

The sanctioned fixture holds only names/defaults/order/types derived from SRS Appendix A;
no preset file or account-bound data is copied into the repository.
"""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"
FIXTURE = ROOT / "tests" / "fixtures" / "inputs" / "asfound-inputs.json"
SRS = ROOT / "docs" / "source" / "SRS.md"
DECL = re.compile(r"^input\s+(int|long|double|bool|string|color)\s+(Inp\w+)\s*=\s*(.+?);\s*$")


def appendix_a_entries():
    text = SRS.read_text(encoding="utf-8")
    section = text[text.index("## Appendix A"):text.index("## Appendix B")]
    entries = []
    for line in section.splitlines():
        m = re.match(r"^\|\s*([^|]+?)\s*\|\s*(.*?)\s*\|$", line)
        if not m or "Inp" not in m.group(2) or m.group(1).strip() == "Group":
            continue
        for token in m.group(2).split("·"):
            token = token.strip().strip("`").strip()
            if not token or "=" not in token:
                continue
            name, default = token.split("=", 1)
            entries.append((name.strip(), default.strip()))
    return entries


def declared_inputs():
    return [m.groups() for line in INPUTS.read_text(encoding="utf-8").splitlines()
            if (m := DECL.match(line))]


class InputsContractTest(unittest.TestCase):
    def test_fixture_matches_srs_appendix_a(self):
        """FR-ENV-002: 88 names/defaults/order match the archived SRS Appendix A."""
        expected = appendix_a_entries()
        self.assertEqual(len(expected), 88)
        data = json.loads(FIXTURE.read_text(encoding="utf-8"))
        self.assertEqual(data["input_count"], 88)
        got = [(item["name"], item["default"]) for item in data["inputs"]]
        self.assertEqual(got, expected)
        self.assertEqual([item["order"] for item in data["inputs"]], list(range(1, 89)))
        self.assertEqual(len({name for name, _ in got}), 88)

    def test_environment_metadata_and_fixture_hygiene(self):
        """FR-ENV-001: reference environment metadata is recorded and fixture has no private data."""
        doc = (ROOT / "docs" / "verification" / "phase1.md").read_text(encoding="utf-8")
        for needle in ("6380", "LiteFinance-MT5-Live", "XAUUSD_l", "M1"):
            self.assertIn(needle, doc)
        fixture_text = FIXTURE.read_text(encoding="utf-8")
        for forbidden in ("autotrade", "License:", "D:" + "\\", "D:/"):
            self.assertNotIn(forbidden, fixture_text)

    def test_all_inputs_are_referenced_outside_declarations(self):
        """R-2/FR-ENV-002: every one of the 87 clone inputs has at least one runtime/module reference."""
        root = ROOT / "src"
        sources = [p for p in root.rglob("*") if p.suffix.lower() in (".mqh", ".mq5") and p.name != "Inputs.mqh"]
        texts = {p: p.read_text(encoding="utf-8") for p in sources}
        declared = [name for _, name, _ in declared_inputs()]
        unreferenced = [name for name in declared
                        if not any(re.search(r"\b" + re.escape(name) + r"\b", text) for text in texts.values())]
        self.assertEqual(unreferenced, [])
        self.assertEqual(len(declared), 87)
        self.assertNotIn("InpSoundOnSessions", declared)

    def test_mql5_declarations_match_fixture_order_and_defaults(self):
        """FR-ENV-002 + owner Q-013/Q-014: fixture keeps 88 archived inputs; clone omits InpSoundOnSessions and sets InpMagic 990012."""
        data = json.loads(FIXTURE.read_text(encoding="utf-8"))
        declared = declared_inputs()
        self.assertEqual(len(declared), 87)
        expected_items = [item for item in data["inputs"] if item["name"] != "InpSoundOnSessions"]
        self.assertEqual(len(expected_items), 87)
        for item, (mql_type, name, literal) in zip(expected_items, declared):
            self.assertEqual(name, item["name"])
            self.assertEqual(mql_type, item["mql_type"])
            expected_literal = f'"{item["default"]}"' if mql_type == "string" else item["default"]
            if name == "InpMagic":
                self.assertEqual(item["default"], "990011")  # reference/SRS baseline preserved
                self.assertEqual(literal, "990012")  # owner-separated clone default (FR-011)
                continue
            self.assertEqual(literal, expected_literal)
        self.assertLessEqual(len(INPUTS.read_text(encoding="utf-8").splitlines()), 300)


if __name__ == "__main__":
    unittest.main()
