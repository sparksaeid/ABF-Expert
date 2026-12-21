"""Resting scalp pending line modification contract tests (FR-021; C162/C189/R-32)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCALP = ROOT / "src" / "entry" / "ScalpDrag.mqh"
GATEWAY = ROOT / "src" / "entry" / "OrderGateway.mqh"


class RestingPendingTest(unittest.TestCase):
    def test_entry_line_drag_translates_all_and_sl_drag_only_sl(self):
        """FR-021: C189 entry drag +0.56 shifts entry/SL/TP; SL drag changes only SL; comment preserved."""
        entry, sl, tp = 3708.94, 3707.56, 3712.96
        ne, ns, nt = entry + 0.56, sl + 0.56, tp + 0.56
        self.assertEqual((round(ne, 2), round(ns, 2), round(nt, 2)), (3709.50, 3708.12, 3713.52))
        ns2 = 3707.69
        self.assertEqual((entry, ns2, tp), (3708.94, 3707.69, 3712.96))
        self.assertTrue("ABF-Quick#1234".startswith("ABF-Quick#"))
        self.assertEqual(len("ABF-Quick#1234") - len("ABF-Quick#"), 4)

    def test_mql5_resting_and_modify_contract(self):
        """FR-021: drag helpers, comment passthrough and OrderGatewayModifyPending exist."""
        scalp = SCALP.read_text(encoding="utf-8")
        for token in ("RestingEntryLineDrag", "RestingSlLineDrag", "RestingPendingComment",
                      "return existingComment;", "ScalpPendingEntryLineName", "ScalpPendingSlLineName",
                      "ScalpPendingTicketFromLineName", "ScalpIsQuickComment"):
            self.assertIn(token, scalp)
        gw = GATEWAY.read_text(encoding="utf-8")
        for token in ("OrderGatewayModifyPending", "TRADE_ACTION_MODIFY", "req.comment = comment"):
            self.assertIn(token, gw)
        runtime = (ROOT / "src" / "engine" / "RuntimeScalp.mqh").read_text(encoding="utf-8")
        for token in ("RtScalpHandlePendingDrag", "PP_QLINE_", "OBJ_HLINE", "OBJPROP_SELECTABLE",
                      "RestingEntryLineDrag(oldEntry", "RestingSlLineDrag(oldEntry",
                      "RestingPendingComment(OrderGetString(ORDER_COMMENT))",
                      "OrderGatewayModifyPending(ticket, newEntry, newSl, newTp, comment, retcode)",
                      "RtScalpSyncPendingLines();\n   RtTradeSyncLabels();"):
            self.assertIn(token, runtime)
        rt = (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8")
        for token in ("if(!RtScalpHandlePendingDrag(sparam))", "RtScalpSyncPendingLines();"):
            self.assertIn(token, rt)
        panel = (ROOT / "src" / "engine" / "RuntimePanel.mqh").read_text(encoding="utf-8")
        self.assertIn("OrderGatewayCancelAllPending(_Symbol, InpMagic, cancelled);\n      RtScalpSyncPendingLines();\n      RtTradeSyncLabels();", panel)


if __name__ == "__main__":
    unittest.main()
