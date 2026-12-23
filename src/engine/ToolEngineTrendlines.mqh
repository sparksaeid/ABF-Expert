// ABF Expert - runtime trendlines renderer (FR-039; R-25).
// Selection reproduces captured anchor/touch fit; names/labels/colors/widths follow live R-25.
#ifndef ABF_TOOL_ENGINE_TRENDLINES_MQH
#define ABF_TOOL_ENGINE_TRENDLINES_MQH
#include "../tools/TrendlineFit.mqh"
#include "../tools/Trendlines.mqh"
#include "../tools/ToolNaming.mqh"
#include "../themes/Themes.mqh"
bool RtTrendlinePairValid(ToolBar &bars[], const int i1, const int i2, const int lastClosed,
                          const double p1, const double p2, const bool resistance,
                          const double tolerance)
{
   for(int k = i1 + 1; k <= lastClosed; k++)
   {
      double line = ToolTrendlinePriceAt(p1, p2, i1, i2, k);
      if(resistance)
      {
         if(bars[k].high - line > tolerance)
            return false;
         if(k > i2 && bars[k].close > line)
            return false;
      }
      else
      {
         if(line - bars[k].low > tolerance)
            return false;
         if(k > i2 && bars[k].close < line)
            return false;
      }
   }
   return true;
}
bool RtTrendlineSelect(ToolBar &bars[], const int lastClosed, const bool resistance,
                       int &bestI1, int &bestI2, double &bestP1, double &bestP2, int &bestTouches)
{
   int n = ArraySize(bars);
   if(n < 30 || lastClosed < 20 || lastClosed >= n)
      return false;
   int pivIdx[512];
   double pivPrice[512];
   int nPiv = 0;
   // Keep the terminal's most recently confirmed right-wing pivot: S2 live evidence shows the
   // reference selects a pivot whose right wing ends on the latest closed bar (age==wing);
   // the R12 difference was a capture-tick race before the new minute's first tick.
   for(int i = TOOL_TL_PIVOT_WING; i <= lastClosed - TOOL_TL_PIVOT_WING && nPiv < 512; i++)
   {
      bool ok = resistance ? ToolStrictFractalHigh(bars, i, TOOL_TL_PIVOT_WING)
                           : ToolStrictFractalLow(bars, i, TOOL_TL_PIVOT_WING);
      if(!ok)
         continue;
      pivIdx[nPiv] = i;
      pivPrice[nPiv] = resistance ? bars[i].high : bars[i].low;
      nPiv++;
   }
   double atr = ToolAtr14(bars, lastClosed);
   if(atr <= 0.0 || nPiv < 2)
      return false;
   double tol = ToolTrendlineTolerance((ENUM_TIMEFRAMES)Period(), atr);
   int bestTouch = 0;
   int bestA2 = -1;
   bestI1 = -1;
   bestI2 = -1;
   bestP1 = 0.0;
   bestP2 = 0.0;
   for(int a = 0; a < nPiv; a++)
   {
      if(lastClosed - pivIdx[a] >= RT_TL_MAX_ANCHOR_AGE)
         continue;
      for(int b = a + 1; b < nPiv; b++)
      {
         if(lastClosed - pivIdx[b] >= RT_TL_MAX_ANCHOR_AGE)
            continue;
         double p1 = pivPrice[a];
         double p2 = pivPrice[b];
         if(!ToolTrendlineAnchorsOrdered(resistance, p1, p2))
            continue;
         if(!RtTrendlinePairValid(bars, pivIdx[a], pivIdx[b], lastClosed, p1, p2, resistance, tol))
            continue;
         int touches = ToolTrendlineTouchCount(p1, p2, pivIdx[a], pivIdx[b],
                                               pivPrice, pivIdx, nPiv, lastClosed, tol);
         if(touches < TOOL_TL_MIN_TOUCHES)
            continue;
         if(bestI1 >= 0 && !ToolTrendlineBetter(touches, pivIdx[b], p1, bestTouch, bestA2, bestP1))
            continue;
         bestTouch = touches;
         bestA2 = pivIdx[b];
         bestI1 = pivIdx[a];
         bestI2 = pivIdx[b];
         bestP1 = p1;
         bestP2 = p2;
      }
   }
   if(bestI1 < 0)
      return false;
   bestTouches = bestTouch;
   return true;
}
// Live reference capture 2026-12-16 selected a 147-bar-old pivot (resistance line);
// runtime accepts anchors younger than 150 closed bars.
const int RT_TL_MAX_ANCHOR_AGE = 150;
int RtTfRole(const ENUM_TIMEFRAMES tf)
{
   if(tf == PERIOD_M1) return 0;
   if(tf == PERIOD_M5) return 1;
   if(tf == PERIOD_M15) return 2;
   if(tf == PERIOD_M30) return 3;
   if(tf == PERIOD_H1) return 4;
   return 0;
}
int RtTfRoleWidth(const int role)
{
   return role >= 3 ? 4 : role + 1;
}
int RtTextWidth(const string text)
{
   TextSetFont("Segoe UI Semibold", -90);
   uint w = 0, h = 0;
   if(!TextGetSize(text, w, h))
      return StringLen(text) * 6;
   return (int)w;
}
void RtRowLabel(const long chartId, const string name, const int x, const string text,
                const long col)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, 8);
   ObjectSetInteger(chartId, name, OBJPROP_ANCHOR, 2);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, col);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n"); ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
}
void RtToolDrawTrendlinesSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, tf, 600, bars))
      return;
   int lastClosed = ArraySize(bars) - 2;
   string tfName = ToolTfName(tf);
   if(tfName == "")
      tfName = EnumToString(tf);
   int role = slot;
   long lineCol = ThemeActiveTimeframeColor(role, g_rtDarkTheme);
   int lineWidth = RtTfRoleWidth(role);
   string rowText[2];
   rowText[0] = "";
   rowText[1] = "";
   for(int side = 0; side < 2; side++)
   {
      bool resistance = side == 0;
      int i1 = -1, i2 = -1, touches = 0;
      double p1 = 0.0, p2 = 0.0;
      if(!RtTrendlineSelect(bars, lastClosed, resistance, i1, i2, p1, p2, touches))
         continue;
      string name = ToolTrendlineName(tf, resistance);
      RtDrawTrendLine(chartId, name, bars[i1].time, p1, bars[i2].time, p2, lineCol);
      ObjectSetInteger(chartId, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(chartId, name, OBJPROP_WIDTH, lineWidth);
      ObjectSetString(chartId, name, OBJPROP_TOOLTIP,
                      tfName + (resistance ? " resistance trendline - touched by "
                                           : " support trendline - touched by ") +
                      IntegerToString(touches) + " swings");
      string oldLabel = name + "_T";
      if(ObjectFind(chartId, oldLabel) >= 0)
         ObjectDelete(chartId, oldLabel);
      if(ToolTrendlinesShowTouches())
         rowText[side] = ToolTrendlinesRowLabel(resistance, tfName, touches);
   }
   if(!ToolTrendlinesShowTouches())
      return;
   int total = 0;
   int w0 = 0, w1 = 0;
   if(rowText[0] != "")
   {
      w0 = RtTextWidth(rowText[0]);
      total += w0;
   }
   if(rowText[1] != "")
   {
      w1 = RtTextWidth(rowText[1]);
      if(total > 0) total += 24;
      total += w1;
   }
   int chartWidth = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_PIXELS);
   int x = (chartWidth - total) / 2;
   int row = 0;
   for(int s = 0; s < 2; s++)
   {
      if(rowText[s] == "")
         continue;
      string rn = "ABFTL_ROW_" + IntegerToString(row);
      RtRowLabel(chartId, rn, x, rowText[s], lineCol);
      x += (s == 0 && rowText[1] != "" ? w0 + 24 : w1);
      row++;
   }
   if(row < 2)
   {
      string extra = "ABFTL_ROW_" + IntegerToString(row);
      if(ObjectFind(chartId, extra) >= 0)
         ObjectDelete(chartId, extra);
   }
}
void RtToolDrawTrendlines(const long chartId)
{
   RtToolDrawTrendlinesSlot(chartId, 0);
}
#endif // ABF_TOOL_ENGINE_TRENDLINES_MQH
