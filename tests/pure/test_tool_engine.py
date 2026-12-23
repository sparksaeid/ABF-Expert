"""Integrated chart-tool rendering subset contract tests (FR-038..FR-044, FR-054, OPS-001)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENGINE = ROOT / "src" / "engine" / "ToolEngine.mqh"
PANEL = ROOT / "src" / "engine" / "RuntimePanel.mqh"
EA = ROOT / "src" / "ABFExpert.mq5"


class ToolEngineTest(unittest.TestCase):
    def test_tool_engine_renders_existing_named_objects(self):
        """FR-038/040..044: runtime draws tools through existing names/math helpers."""
        src = ENGINE.read_text(encoding="utf-8")
        src += (ROOT / "src" / "engine" / "ToolEngineEma.mqh").read_text(encoding="utf-8")
        src += (ROOT / "src" / "engine" / "ToolEngineTrendlines.mqh").read_text(encoding="utf-8")
        src += (ROOT / "src" / "engine" / "ToolEngineTfc.mqh").read_text(encoding="utf-8")
        src += (ROOT / "src" / "engine" / "ToolEngineFvg.mqh").read_text(encoding="utf-8")
        for token in ("RtLoadBars", "CopyRates", "RtDrawTrendLine", "RtDrawTextObj",
                      "RtDrawRectObj", "RtToolDrawEma", "RtToolDrawPoc", "RtToolDrawFib",
                      "RtToolDrawFvg", "RtToolDrawIfvg", "RtToolDrawTfc", "RtToolEngineSync",
                      "ToolEmaPeriod", "ToolEmaSegmentName", "ToolEmaEndLabelName",
                      "PocComputePrice", "bars[0].time", "bars[n - 1].time + 100", "ToolPocLineName", "ToolPocLabelText",
                      "ToolFibLevelPrice", "ToolFibLevelLineName", "ToolFibLevelTextName",
                      "pEnd, pStart", "ToolFibLevelPrice(pEnd, pStart, 5)",
                      "ToolFibSoftColor", "ToolFibLegendColor", "ToolFibZoneColor",
                      "idx == 4 || idx == 5", "iTime(_Symbol, PERIOD_CURRENT, 0)",
                      "InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT)",
                      "ToolFibZoneName", "ToolFibLegendName", "FvgDetectAt", "FvgFillRatio",
                      "FvgStateAtPrice", "FvgZoneName", "FvgLabelName", "IfvgDetect",
                      "IfvgZoneName", "IfvgLabelName", "IfvgMidName", "IfvgLabelText",
                      "RtFvgLast200Candidates", "FvgVolumeDelta", "FvgTotalScore",
                      "FvgGradeIsA", "FvgLabelText", "RtFvgTooltip",
                      "ToolTfcObjectName", "OBJ_TREND", "OBJ_TEXT", "OBJ_RECTANGLE",
                      "OBJPROP_RAY_RIGHT", "OBJPROP_FILL"):
            self.assertIn(token, src)
        self.assertLessEqual(len(ENGINE.read_text(encoding="utf-8").splitlines()), 300)
        self.assertLessEqual(len(src.splitlines()), 900)
        naming = (ROOT / "src" / "tools" / "ToolNaming.mqh").read_text(encoding="utf-8")
        for prefix in ("ABFEMA_", "ABFPOC_", "ABFFIB_", "ABFTFC_"):
            self.assertIn(prefix, naming)
        self.assertIn("FVGQS_", (ROOT / "src" / "tools" / "Fvg.mqh").read_text(encoding="utf-8"))
        self.assertIn("ABFIFVG_", (ROOT / "src" / "tools" / "Ifvg.mqh").read_text(encoding="utf-8"))

    def test_remaining_tool_families_render_through_contracts(self):
        """FR-039/045..052: trendlines, structure, OB, S/D, RSI div, Ichimoku, key levels, sessions."""
        root = ROOT / "src" / "engine"
        files = {
            "ToolEngineOverlay.mqh": ("RtToolDrawKeyLevels", "KeyLevelsLineName",
                                      "KeyLevelsTextName", "KeyLevelsColor", "KeyLevelsStyle"),
            "ToolEngineTrendlines.mqh": ("RtToolDrawTrendlines", "ToolTrendlinePriceAt",
                                         "ToolTrendlineTolerance", "ThemeActiveTimeframeColor",
                                         "i <= lastClosed - TOOL_TL_PIVOT_WING",
                                         "ABFTL_ROW_", "ToolTrendlinesRowLabel", "if(!ToolTrendlinesShowTouches())"),
            "ToolEngineEma.mqh": ("RtToolDrawEma", "ToolEmaPeriod", "ToolEmaSegmentName",
                                  "ToolEmaEndLabelName", "ToolEmaBoxName", "int lastBar = n - 1",
                                  'ToolEmaBoxName("BG")', "EmaWindowStartIndex", "EmaNeedsLiveTail",
                                  "EmaEndLabelText", "ThemeActiveTimeframeColor"),
            "ToolEnginePrice.mqh": ("RtToolDrawStructure", "RtToolDrawOrderBlocks",
                                    "StructureDetectEvents", "StructureProcessBars",
                                    "if(e == 0)", "StructureLineName",
                                    "StructureTextName", "OBJPROP_BACK",
                                    "ObMemberInvariants", "ObZoneName", "ObMidName",
                                    "ObTextName", "ObTextPattern", "ObStateText",
                                    "ObBoundedScoreCandidate", "ObBoundedGradeCandidate",
                                    "activeEnd", "textCol = 16777215", "OBJPROP_ANCHOR, 8"),
            "ToolEngineRsiSd.mqh": ("RtToolDrawRsiDivergence", "RtToolDrawSupplyDemand",
                                    "RsiWilder14", "RsiBullTriplet", "RsiBearTriplet",
                                    "RsiDivLineName", "RsiDivLabelName", "RsiDivColor",
                                    "RsiWindowLabelName", "RsiWindowLineName",
                                    "SdStrongMother", "SdGradeA", "SdGradeB", "SdOppositeRangeOk",
                                    "SdConfirmationStrong", "SdZoneName", "SdRectName",
                                    "SdLabelName", "SdLabelPattern", "SdTooltip",
                                    "PeriodSeconds(tfs[slot]) < chartPeriodSec", "40 * chartPeriodSec"),
            "ToolEngineIchimoku.mqh": ("RtToolDrawIchimoku", "RtToolDrawSessions",
                                       "RtDrawCloudTriangle", "OBJ_TRIANGLE",
                                       "IchimokuMidPrice", "IchimokuSpanA", "IchimokuBlendColor",
                                       "IchimokuTenkanName", "IchimokuKijunName",
                                       "IchimokuCloudAName", "IchimokuCloudBName",
                                       "IchimokuChikouName", "SessionServerOpenMinutes",
                                       "SessionServerCloseMinutes", "SessionBandName",
                                       "SessionBandColor"),
        }
        for filename, tokens in files.items():
            path = root / filename
            src = path.read_text(encoding="utf-8")
            self.assertLess(len(src.splitlines()), 300, filename)
            for token in tokens:
                self.assertIn(token, src, f"{filename}: {token}")
            for forbidden in ("OrderSend(", "PositionClose", "PositionModify(", "WebRequest("):
                self.assertNotIn(forbidden, src)
        engine = ENGINE.read_text(encoding="utf-8")
        for token in ("ToolEngineOverlay.mqh", "ToolEngineTrendlines.mqh", "ToolEngineEma.mqh",
                      "ToolEngineIchimoku.mqh", "ToolEnginePrice.mqh", "ToolEngineRsiSd.mqh",
                      "RtToolDrawTrendlines(chartId)", "RtToolDrawEma(chartId)",
                      "RtToolDrawStructure(chartId)",
                      "RtToolDrawOrderBlocks(chartId)", "RtToolDrawSupplyDemand(chartId)",
                      "RtToolDrawRsiDivergence(chartId)", "RtToolDrawIchimoku(chartId)",
                      "RtToolDrawKeyLevels(chartId)", "RtToolDrawSessions(chartId)"):
            self.assertIn(token, engine)

    def test_tool_engine_is_wired_and_delegates_toggle_cleanup(self):
        """FR-038: runtime router syncs rendering on toggle-on and relies on registry delete."""
        panel = PANEL.read_text(encoding="utf-8")
        ea = EA.read_text(encoding="utf-8")
        self.assertIn('#include "ToolEngine.mqh"', panel)
        self.assertIn("RtToolEngineSync(ChartID(), toolId, state == 1);", panel)
        self.assertIn("RtToolDeletePrefixObjects(chartId, prefix);", ENGINE.read_text(encoding="utf-8"))
        self.assertIn("RtToolEngineRefreshAll(const long chartId)", ENGINE.read_text(encoding="utf-8"))
        self.assertIn("RtToolEngineRefreshAll(ChartID());", (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8"))
        self.assertIn('#include "engine/ToolEngine.mqh"', ea)
        for forbidden in ("OrderSend(", "PositionClose", "PositionModify(", "WebRequest("):
            self.assertNotIn(forbidden, ENGINE.read_text(encoding="utf-8"))

    def test_multi_timeframe_slot_buttons_and_persistence_contract(self):
        """FR-037/040..043: subbuttons own independent slots; refresh/sync/delete per slot; keys match R-05."""
        slots = (ROOT / "src" / "engine" / "ToolEngineSlots.mqh").read_text(encoding="utf-8")
        for token in ("RtSlotPrefix", "RtToolSlotSync", "RtRefreshMultiToolSlots",
                      "ABFEMA_", "ABFFIB_", "ABFPOC_", "ABFTFC_", "ABFTL_", "ABFEMB",
                      "RtToolDrawEmaSlot", "RtToolDrawFibSlot", "RtToolDrawPocSlot",
                      "RtToolDrawTfcSlot", "RtToolDrawTrendlinesSlot", "ABFTL_ROW_",
                      "ToolSubSlotValid", "ToolTfcSlotValid"):
            self.assertIn(token, slots)
        tools = (ROOT / "src" / "engine" / "RuntimeTools.mqh").read_text(encoding="utf-8")
        for token in ("RtMultiToolButtonInfo", "RtSlotButtonActive", "RtToggleMultiToolButton",
                      "RtLoadToolSlots", "RtSaveToolSlots", "RtHandleEmaChipClick",
                      '"PPUI_BTN_EMAH"', '"PPUI_BTN_FIBH"', '"PPUI_BTN_POCH"', '"PPUI_BTN_TLH"',
                      '"PPUI_BTN_TFC"', '"tlon"', '"tlh"', '"emaon"', '"emah"', '"fibon"',
                      '"fibh"', '"pocon"', '"poch"', '"tfc"', '"emachip"',
                      "ToolSubSlotValid", "ToolTfcSlotValid", "if(!valid)"):
            self.assertIn(token, tools)
        naming = (ROOT / "src" / "tools" / "ToolNaming.mqh").read_text(encoding="utf-8")
        for token in ("ToolSlotTimeframe", "ToolTfcSlotTimeframe", "ToolSlotTimeframeForChart",
                      "ToolTfcSlotTimeframeForChart", "ToolSubSlotValid", "ToolTfcSlotValid",
                      "ToolStandardTfIndexForChart", "ToolStandardTimeframeForIndex",
                      "seconds >= 300", "seconds >= 900", "seconds >= 1800", "seconds >= 3600",
                      "seconds >= 14400", "seconds >= 86400", "seconds >= 604800"):
            self.assertIn(token, naming)
        # Floor-index validity model: M1 base0 .. W1 base7; sub slots and TFC slots consume higher steps.
        slot_valid = lambda base, slot: 0 <= slot <= 4 and (slot == 0 or base + slot <= 7)
        tfc_valid = lambda base, slot: 0 <= slot <= 3 and base + 1 + slot <= 7
        self.assertTrue(slot_valid(0, 4) and slot_valid(4, 3) and slot_valid(5, 2) and slot_valid(6, 1))
        self.assertFalse(slot_valid(4, 4) or slot_valid(5, 3) or slot_valid(6, 2) or slot_valid(7, 1))
        self.assertTrue(tfc_valid(0, 3) and tfc_valid(4, 2) and tfc_valid(5, 1) and tfc_valid(6, 0))
        self.assertFalse(tfc_valid(4, 3) or tfc_valid(5, 2) or tfc_valid(6, 1) or tfc_valid(7, 0))


if __name__ == "__main__":
    unittest.main()
