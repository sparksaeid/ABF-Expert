"""Sound toggle/state/no-audio-emulation contract tests (FR-060; C018/C019/D-04)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SND = ROOT / "src" / "diag" / "Sound.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"
QUESTIONS = ROOT / "docs" / "open-questions.md"


class SoundStateTest(unittest.TestCase):
    def test_sound_toggle_state_and_no_emulation(self):
        """FR-060: toggle/state/tooltip persisted; InpSoundOnSessions; zero sound emulation/assets (D-04)."""
        src = SND.read_text(encoding="utf-8")
        for token in ("SoundToggleEnabled", "SoundSetEnabled", 'StatePanelKey(symbol, account, "sound")',
                      "InpSoundOnSessions", "SoundButtonColor", "7457838", "4471351",
                      "SoundTooltip", "Robot voice ON (green) / OFF (grey = silent)",
                      "SoundEmulationShipped", "return false;"):
            self.assertIn(token, src)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn("input bool InpSoundOnSessions = true;", inputs)
        self.assertNotIn("PlaySound", src)
        self.assertNotIn("WaveFile", src)
        self.assertIn("D-04", src)


if __name__ == "__main__":
    unittest.main()
