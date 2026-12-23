// ABF Expert - runtime chart-tool rendering subset (EMA, POC, Fibonacci, FVG, IFVG, TFC).
// Contract helpers provide exact names/math; full parity against all golden fixtures remains a release gate.
#ifndef ABF_TOOL_ENGINE_MQH
#define ABF_TOOL_ENGINE_MQH
#include "../tools/ToolBase.mqh"
#include "../tools/Ema.mqh"
#include "../tools/Fibonacci.mqh"
#include "../tools/Poc.mqh"
#include "../tools/Fvg.mqh"
#include "../tools/Ifvg.mqh"
#include "../tools/HigherTfCandles.mqh"
#include "../tools/ToolRegistry.mqh"
#include "../core/Inputs.mqh"
bool RtLoadBars(const string symbol, const ENUM_TIMEFRAMES tf, const int count, ToolBar &bars[])
{
   MqlRates rates[];
   int copied = CopyRates(symbol, tf, 0, count, rates);
   if(copied <= 0)
      return false;
   ArraySetAsSeries(rates, false);
   ArrayResize(bars, copied);
   for(int i = 0; i < copied; i++)
   {
      bars[i].time = rates[i].time;
      bars[i].open = rates[i].open;
      bars[i].high = rates[i].high;
      bars[i].low = rates[i].low;
      bars[i].close = rates[i].close;
      bars[i].tick_volume = rates[i].tick_volume;
   }
   return true;
}
void RtDrawTrendLine(const long chartId, const string name, const datetime t1, const double p1,
                     const datetime t2, const double p2, const long lineColor)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TREND, 0, t1, p1, t2, p2);
   ObjectMove(chartId, name, 0, t1, p1);
   ObjectMove(chartId, name, 1, t2, p2);
   ObjectSetInteger(chartId, name, OBJPROP_RAY_RIGHT, false); ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1); ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
}
void RtDrawTextObj(const long chartId, const string name, const datetime t, const double p,
                   const string text, const long lineColor)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TEXT, 0, t, p);
   ObjectMove(chartId, name, 0, t, p);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor); ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
}
void RtDrawRectObj(const long chartId, const string name, const datetime t1, const double p1,
                   const datetime t2, const double p2, const long lineColor, const bool fill)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   ObjectMove(chartId, name, 0, t1, p1);
   ObjectMove(chartId, name, 1, t2, p2);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_FILL, fill);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
}
#include "ToolEngineTrendlines.mqh"
#include "ToolEngineEma.mqh"
#include "ToolEngineOverlay.mqh"
#include "ToolEngineIchimoku.mqh"
#include "ToolEnginePrice.mqh"
#include "ToolEngineRsiSd.mqh"
#include "ToolEngineTfc.mqh"
#include "ToolEngineFvg.mqh"
void RtToolDrawPocSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
   ToolBar bars[];
   int count = InpPOCBars > 0 ? InpPOCBars : 1;
   if(!RtLoadBars(_Symbol, tf, count, bars)) return;
   int n = ArraySize(bars);
   double poc = PocComputePrice(bars, 0, n, InpPOCBins);
   datetime tFuture = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(tFuture > 0) tFuture += (datetime)(InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT));
   else tFuture = bars[n - 1].time + 100 * PeriodSeconds(tf);
   long col = ToolPocSlotColor(slot, g_rtDarkTheme);
   string lineName = ToolPocLineName(slot);
   RtDrawTrendLine(chartId, lineName, bars[0].time, poc, tFuture, poc, col);
   ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 2);
   ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP, "\n");
   string textName = "ABFPOC_" + IntegerToString(slot) + "_T";
   RtDrawTextObj(chartId, textName, tFuture, poc, ToolPocLabelText(slot), col);
   ObjectSetString(chartId, textName, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, 4);
   ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "\n");
}
void RtToolDrawPoc(const long chartId)
{
   RtToolDrawPocSlot(chartId, 0);
}
void RtToolDrawFibSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, tf, 500, bars))
      return;
   int n = ArraySize(bars);
   int lastClosed = n - 2;
   int wing = MathMax(1, ToolFibSwingWing());
   int highIdx = -1, lowIdx = -1;
   for(int i = lastClosed - wing; i >= wing; i--)
   {
      if(highIdx < 0 && ToolStrictFractalHigh(bars, i, wing))
         highIdx = i;
      if(lowIdx < 0 && ToolStrictFractalLow(bars, i, wing))
         lowIdx = i;
      if(highIdx >= 0 && lowIdx >= 0)
         break;
   }
   if(highIdx < 0 || lowIdx < 0)
      return;
   double high = bars[highIdx].high;
   double low = bars[lowIdx].low;
   datetime tStart = bars[lowIdx < highIdx ? lowIdx : highIdx].time;
   datetime tEnd = bars[lowIdx < highIdx ? highIdx : lowIdx].time;
   double pStart = lowIdx < highIdx ? low : high;
   double pEnd = lowIdx < highIdx ? high : low;
   datetime tFuture = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(tFuture > 0) tFuture += (datetime)(InpFibExtendBars * PeriodSeconds(PERIOD_CURRENT));
   else tFuture = bars[n - 1].time + 100 * PeriodSeconds(tf);
   long lineCol = ThemeActiveTimeframeColor(slot, g_rtDarkTheme);
   long softCol = ToolFibSoftColor(slot, g_rtDarkTheme);
   string tfName = ToolTfName(tf);
   for(int idx = 0; idx < 7; idx++)
   {
      double price = ToolFibLevelPrice(pEnd, pStart, idx);
      long col = (idx == 4 || idx == 5) ? lineCol : softCol;
      string lineName = ToolFibLevelLineName(slot, idx);
      RtDrawTrendLine(chartId, lineName, tEnd, price, tFuture, price, col);
      ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, 2);
      ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP, "\n");
      string textName = ToolFibLevelTextName(slot, idx);
      string labelText = DoubleToString(ToolFibLevelRatio(idx), 3);
      if(slot > 0 && tfName != "")
         labelText = tfName + " " + labelText;
      RtDrawTextObj(chartId, textName, tFuture, price, labelText, col);
      ObjectSetString(chartId, textName, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, 4);
      ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "\n");
   }
   string legName = ToolFibLegendName(slot);
   RtDrawTrendLine(chartId, legName, tStart, pStart, tEnd, pEnd,
                   ToolFibLegendColor(slot, g_rtDarkTheme));
   ObjectSetInteger(chartId, legName, OBJPROP_STYLE, 2);
   ObjectSetInteger(chartId, legName, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, legName, OBJPROP_TOOLTIP, "\n");
   string zoneName = ToolFibZoneName(slot);
   RtDrawRectObj(chartId, zoneName, tEnd, ToolFibLevelPrice(pEnd, pStart, 4),
                 tFuture, ToolFibLevelPrice(pEnd, pStart, 5),
                 ToolFibZoneColor(slot, g_rtDarkTheme), true);
   ObjectSetInteger(chartId, zoneName, OBJPROP_STYLE, 0);
   ObjectSetInteger(chartId, zoneName, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, zoneName, OBJPROP_TOOLTIP, "\n");
}
void RtToolDrawFib(const long chartId)
{
   RtToolDrawFibSlot(chartId, 0);
}
void RtToolDeletePrefixObjects(const long chartId, const string prefix)
{
   if(prefix == "")
      return;
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, prefix) == 0)
         ObjectDelete(chartId, name);
   }
}
string RtToolPrefixForId(const string toolId)
{
   int idx = ToolRegistryFind(toolId);
   return idx >= 0 ? g_toolPrefixes[idx] : "";
}
void RtToolEngineSync(const long chartId, const string toolId, const bool enabled)
{
   if(!enabled)
   {
      if(toolId == "ema")
         RtToolDeletePrefixObjects(chartId, "ABFEMB");
      return; // ToolRegistryToggle already deleted this tool's prefix objects
   }
   string prefix = RtToolPrefixForId(toolId);
   if(prefix == "")
      return;
   RtToolDeletePrefixObjects(chartId, prefix);
   if(toolId == "ema")
      RtToolDrawEma(chartId);
   else if(toolId == "poc")
      RtToolDrawPoc(chartId);
   else if(toolId == "fibonacci")
      RtToolDrawFib(chartId);
   else if(toolId == "fvg")
      RtToolDrawFvg(chartId);
   else if(toolId == "ifvg")
      RtToolDrawIfvg(chartId);
   else if(toolId == "tfc")
      RtToolDrawTfc(chartId);
   else if(toolId == "trendlines")
      RtToolDrawTrendlines(chartId);
   else if(toolId == "structure")
      RtToolDrawStructure(chartId);
   else if(toolId == "orderblock")
      RtToolDrawOrderBlocks(chartId);
   else if(toolId == "supplydemand")
      RtToolDrawSupplyDemand(chartId);
   else if(toolId == "rsidiv")
      RtToolDrawRsiDivergence(chartId);
   else if(toolId == "ichimoku")
      RtToolDrawIchimoku(chartId);
   else if(toolId == "keylevels")
      RtToolDrawKeyLevels(chartId);
   else if(toolId == "sessions")
      RtToolDrawSessions(chartId);
}
#include "ToolEngineSlots.mqh"
void RtToolEngineRefreshAll(const long chartId)
{
   int count = ArraySize(g_toolIds);
   for(int i = 0; i < count; i++)
   {
      string id = g_toolIds[i];
      if(id == "news" || id == "candletimer" || id == "ema" || id == "fibonacci" ||
         id == "poc" || id == "trendlines" || id == "tfc") continue;
      if(g_toolEnabled[i]) RtToolEngineSync(chartId, id, true);
      else RtToolDeletePrefixObjects(chartId, g_toolPrefixes[i]);
   }
   RtCleanupSimpleToolObjects(chartId);
   RtRefreshMultiToolSlots(chartId);
   if(g_rtBosOn || g_rtChochOn) RtToolDrawStructure(chartId);
}
#endif // ABF_TOOL_ENGINE_MQH
