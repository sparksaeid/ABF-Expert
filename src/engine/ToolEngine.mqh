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
   ObjectSetInteger(chartId, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
}

void RtDrawTextObj(const long chartId, const string name, const datetime t, const double p,
                   const string text, const long lineColor)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TEXT, 0, t, p);
   ObjectMove(chartId, name, 0, t, p);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 8);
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

#include "ToolEngineOverlay.mqh"
#include "ToolEngineIchimoku.mqh"
#include "ToolEnginePrice.mqh"
#include "ToolEngineRsiSd.mqh"

void RtToolDrawEma(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, InpEMABars + 1, bars))
      return;
   for(int p = 0; p < 5; p++)
   {
      double period = ToolEmaPeriod(p);
      double alpha = 2.0 / (period + 1.0);
      double ema = bars[0].close;
      for(int i = 1; i < ArraySize(bars); i++)
      {
         double prevEma = ema;
         ema = alpha * bars[i].close + (1.0 - alpha) * ema;
         RtDrawTrendLine(chartId, ToolEmaSegmentName(0, p, i), bars[i - 1].time, prevEma,
                         bars[i].time, ema, 5264367 + p);
      }
      RtDrawTextObj(chartId, ToolEmaEndLabelName(0, p), bars[ArraySize(bars) - 1].time, ema,
                    DoubleToString(period, 0), 5264367 + p);
   }
}

void RtToolDrawPoc(const long chartId)
{
   ToolBar bars[];
   int count = InpPOCBars > 0 ? InpPOCBars : 1;
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, count, bars))
      return;
   double poc = PocComputePrice(bars, 0, ArraySize(bars), InpPOCBins);
   datetime tFuture = bars[ArraySize(bars) - 1].time + 100 * PeriodSeconds(PERIOD_CURRENT);
   long col = ToolPocSlotColor(0, g_rtDarkTheme);
   string lineName = ToolPocLineName(0);
   RtDrawTrendLine(chartId, lineName, bars[0].time, poc, tFuture, poc, col);
   ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 2);
   ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP, "\n");
   string textName = "ABFPOC_0_T";
   RtDrawTextObj(chartId, textName, tFuture, poc, ToolPocLabelText(0), col);
   ObjectSetString(chartId, textName, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, 4);
   ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "\n");
}

void RtToolDrawFib(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 500, bars))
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
   datetime tLeg1 = bars[MathMin(highIdx, lowIdx)].time;
   datetime tLeg2 = bars[MathMax(highIdx, lowIdx)].time;
   datetime tFuture = bars[lastClosed].time + 100 * PeriodSeconds(PERIOD_CURRENT);
   long lineCol = g_rtDarkTheme ? 16742697 : 14440985;
   long softCol = g_rtDarkTheme ? 37375 : 14775100;
   for(int idx = 0; idx < 7; idx++)
   {
      double price = ToolFibLevelPrice(low, high, idx);
      long col = idx >= 4 ? lineCol : softCol;
      string lineName = ToolFibLevelLineName(0, idx);
      RtDrawTrendLine(chartId, lineName, tLeg2, price, tFuture, price, col);
      ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, 2);
      ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP, "\n");
      string textName = ToolFibLevelTextName(0, idx);
      RtDrawTextObj(chartId, textName, tFuture, price,
                    DoubleToString(ToolFibLevelRatio(idx), 3), col);
      ObjectSetString(chartId, textName, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, 4);
      ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "\n");
   }
   string legName = ToolFibLegendName(0);
   RtDrawTrendLine(chartId, legName, tLeg1, high, tLeg2, low,
                   g_rtDarkTheme ? 16742697 : 15242346);
   ObjectSetInteger(chartId, legName, OBJPROP_STYLE, 2);
   ObjectSetInteger(chartId, legName, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, legName, OBJPROP_TOOLTIP, "\n");
   string zoneName = ToolFibZoneName(0);
   RtDrawRectObj(chartId, zoneName, tLeg2, ToolFibGoldenZoneUpper(high, low),
                 tFuture, ToolFibGoldenZoneLower(high, low),
                 g_rtDarkTheme ? 5490688 : 16309969, false);
   ObjectSetInteger(chartId, zoneName, OBJPROP_STYLE, 0);
   ObjectSetInteger(chartId, zoneName, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, zoneName, OBJPROP_TOOLTIP, "\n");
}

void RtToolDrawFvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_M1, 500, bars))
      return;
   int id = 0;
   for(int i = 2; i < ArraySize(bars) - 1 && id < 200; i++)
   {
      FvgZone zone;
      if(!FvgDetectAt(bars, i, ArraySize(bars) - 1, zone))
         continue;
      double fill = FvgFillRatio(bars, i, zone);
      if(FvgStateFromFill(fill) == ABF_FVG_REMOVED)
         continue;
      RtDrawRectObj(chartId, FvgZoneName(id), zone.time1, zone.top, zone.time2, zone.bottom,
                    zone.isBull ? 49151 : 255, false);
      RtDrawTextObj(chartId, FvgLabelName(id), zone.time1, zone.top, "FVG", 12828350);
      id++;
   }
}

void RtToolDrawIfvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_M1, 500, bars))
      return;
   int id = 0;
   for(int i = 2; i < ArraySize(bars) - 1 && id < 100; i++)
   {
      IfvgZone zone;
      if(!IfvgDetect(bars, i, ArraySize(bars) - 1, zone))
         continue;
      RtDrawRectObj(chartId, IfvgZoneName(id), zone.time1, zone.top, zone.time2, zone.bottom,
                    zone.isBull ? 49151 : 255, false);
      RtDrawTextObj(chartId, IfvgLabelName(id), zone.time1, zone.top,
                    IfvgLabelText(zone.isBull, zone.retests), 12828350);
      RtDrawTrendLine(chartId, IfvgMidName(id), zone.time1, zone.mid, zone.time2, zone.mid, 12828350);
      id++;
   }
}

void RtToolDrawTfc(const long chartId)
{
   ToolBar bars[];
   int count = InpTFCandleCount > 0 ? InpTFCandleCount : 1;
   if(!RtLoadBars(_Symbol, PERIOD_M5, count, bars))
      return;
   for(int i = 0; i < ArraySize(bars); i++)
   {
      RtDrawRectObj(chartId, ToolTfcObjectName(0, i, "U"), bars[i].time, bars[i].high,
                    bars[i].time, bars[i].low, 5264367, false);
      RtDrawRectObj(chartId, ToolTfcObjectName(0, i, "B"), bars[i].time, bars[i].open,
                    bars[i].time, bars[i].close, 5264367, true);
      RtDrawTrendLine(chartId, ToolTfcObjectName(0, i, "L"), bars[i].time, bars[i].low,
                      bars[i].time, bars[i].open, 5264367);
   }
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
      return; // ToolRegistryToggle already deleted this tool's prefix objects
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

void RtToolEngineRefreshAll(const long chartId)
{
   int count = ArraySize(g_toolIds);
   for(int i = 0; i < count; i++)
      if(g_toolEnabled[i] && g_toolIds[i] != "news" && g_toolIds[i] != "candletimer")
         RtToolEngineSync(chartId, g_toolIds[i], true);
}

#endif // ABF_TOOL_ENGINE_MQH
