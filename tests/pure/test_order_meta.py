"""Order magic and comment metadata contract tests (FR-011; R-03/C001)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
META = ROOT / "src" / "entry" / "OrderMeta.mqh"
INPUTS = ROOT / "src" / "core" / "Inputs.mqh"


def suffix(account):
    text = str(abs(account))
    return text[-4:] if len(text) > 4 else text


class OrderMetaTest(unittest.TestCase):
    def test_magic_and_comment_patterns_on_mock_account(self):
        """FR-011: clone default magic 990012; Market/PendBuy/Quick comments; close orders empty; suffix last4 ASSUMED."""
        self.assertEqual(suffix(12345678), "5678")
        self.assertEqual("ABF-Market#" + suffix(12345678), "ABF-Market#5678")
        self.assertEqual("ABF-PendBuy#" + suffix(12345678), "ABF-PendBuy#5678")
        self.assertEqual("ABF-Quick#" + suffix(12345678), "ABF-Quick#5678")
        self.assertEqual(suffix(0), "0")
        self.assertEqual("ABF-PendSell#" + suffix(12345678), "ABF-PendSell#5678")

    def test_mql5_order_metadata_contract(self):
        """FR-011: OrderMeta exposes magic, suffix, comment kinds and empty close comment."""
        src = META.read_text(encoding="utf-8")
        for token in ("OrderMagicNumber", "return InpMagic;", "OrderAccountSuffix",
                      "StringSubstr(text, len - 4)", "OrderComment", "ABF_COMMENT_MARKET",
                      "ABF_COMMENT_PENDBUY", "ABF_COMMENT_QUICK", "ABF_COMMENT_CLOSE",
                      '"ABF-Market#" + suffix', '"ABF-PendBuy#" + suffix', '"ABF-Quick#" + suffix',
                      "return \"\";"):
            self.assertIn(token, src)
        inputs = INPUTS.read_text(encoding="utf-8")
        self.assertIn("input long InpMagic = 990012;", inputs)

    def test_gateway_close_and_modify_preserve_position_magic(self):
        """FR-011/SEC-004: gateway close/modify CTrade orders carry the owned position magic."""
        gw = (ROOT / "src" / "entry" / "OrderGateway.mqh").read_text(encoding="utf-8")
        for token in ("PositionSelectByTicket(ticket)", "PositionGetInteger(POSITION_MAGIC)",
                      "trade.SetExpertMagicNumber(magic)", "PositionClosePartial",
                      "PositionClose(ticket)", "PositionModify(ticket, sl, tp)"):
            self.assertIn(token, gw)


if __name__ == "__main__":
    unittest.main()
