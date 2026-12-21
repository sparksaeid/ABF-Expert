// ABF Expert - runtime higher-timeframe candles renderer (FR-043; live parity).
#ifndef ABF_TOOL_ENGINE_TFC_MQH
#define ABF_TOOL_ENGINE_TFC_MQH
#include "../tools/HigherTfCandles.mqh"
void RtToolDrawTfcSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolTfcSlotTimeframe(slot);
   ToolBar bars[];
   int count = InpTFCandleCount > 0 ? InpTFCandleCount : 1;
   if(!RtLoadBars(_Symbol, tf, count, bars)) return;
   int periodSec = PeriodSeconds(tf);
   int padSec = periodSec * InpTFCandleGapPct / 100;
   for(int i = 0; i < ArraySize(bars); i++)
   {
      bool bull = bars[i].close >= bars[i].open;
      long col = bull ? (g_rtDarkTheme ? 6184733 : 13489043) : (g_rtDarkTheme ? 3749249 : 11053559);
      double bodyLo = MathMin(bars[i].open, bars[i].close);
      double bodyHi = MathMax(bars[i].open, bars[i].close);
      datetime t1 = bars[i].time + padSec;
      datetime t2 = bars[i].time + periodSec - padSec;
      datetime center = bars[i].time + periodSec / 2;
      string bName = ToolTfcObjectName(slot, i, "B");
      RtDrawRectObj(chartId, bName, t1, bodyLo, t2, bodyHi, col, true);
      ObjectSetInteger(chartId, bName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, bName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, bName, OBJPROP_TOOLTIP, "\n");
      string lName = ToolTfcObjectName(slot, i, "L");
      RtDrawTrendLine(chartId, lName, center, bodyLo, center, bars[i].low, col);
      ObjectSetInteger(chartId, lName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, lName, OBJPROP_WIDTH, 2);
      ObjectSetString(chartId, lName, OBJPROP_TOOLTIP, "\n");
      string uName = ToolTfcObjectName(slot, i, "U");
      RtDrawTrendLine(chartId, uName, center, bodyHi, center, bars[i].high, col);
      ObjectSetInteger(chartId, uName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, uName, OBJPROP_WIDTH, 2);
      ObjectSetString(chartId, uName, OBJPROP_TOOLTIP, "\n");
   }
}
void RtToolDrawTfc(const long chartId)
{
   RtToolDrawTfcSlot(chartId, 0);
}
#endif // ABF_TOOL_ENGINE_TFC_MQH
