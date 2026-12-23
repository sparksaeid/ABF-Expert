"""Owner removal of robot sound button/input/subsystem contract (2026-12-23; FR-060 override)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOUND = ROOT / "src" / "diag" / "Sound.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"
LAYOUT = ROOT / "src" / "panel" / "PanelLayout.mqh"
QUESTIONS = ROOT / "docs" / "open-questions.md"
SRC = ROOT / "src"


class SoundStateTest(unittest.TestCase):
    def test_sound_control_input_and_subsystem_removed(self):
        """Owner direction 2026-12-23: no robot sound button/state/input/subsystem in clone."""
        self.assertFalse(SOUND.exists())
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertNotIn("InpSoundOnSessions", inputs)
        layout = LAYOUT.read_text(encoding="utf-8")
        for token in ("PPUI_BTN_SOUND", "PPUI_SPREAD", "Robot voice", "42 pts"):
            self.assertNotIn(token, layout)
        self.assertIn("PPUI_BTN_KEYS", layout)
        texts = "\n".join(p.read_text(encoding="utf-8", errors="replace")
                          for p in SRC.rglob("*") if p.suffix.lower() in (".mqh", ".mq5"))
        for token in ("PlaySound", "WaveFile", "SoundToggleEnabled", "SoundSetEnabled",
                      "g_rtSoundOn", "InpSoundOnSessions", "diag/Sound.mqh"):
            self.assertNotIn(token, texts)
        self.assertIn("Q-014", QUESTIONS.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
