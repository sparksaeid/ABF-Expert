// ABF Expert - runtime FVG/IFVG renderers (FR-044; R-27/R-28).
#ifndef ABF_TOOL_ENGINE_FVG_MQH
#define ABF_TOOL_ENGINE_FVG_MQH

#include "../tools/Fvg.mqh"
#include "../tools/FvgScore.mqh"
#include "../tools/Ifvg.mqh"

// Collect last 200 raw 3-bar M1 gap candidates, oldest first (suffix = buffer index).
int RtFvgLast200Candidates(ToolBar &bars[], int &out[])
{
   int n = ArraySize(bars);
   int found = 0;
   ArrayResize(out, 0);
   for(int i = n - 1; i >= 2 && found < 200; i--)
   {
      if(bars[i].low > bars[i - 2].high || bars[i].high < bars[i - 2].low)
      {
         ArrayResize(out, found + 1);
         out[found] = i;
         found++;
      }
   }
   for(int a = 0; a < found / 2; a++)
   {
      int tmp = out[a];
      out[a] = out[found - 1 - a];
      out[found - 1 - a] = tmp;
   }
   return found;
}

double RtFvgAtrProxy(ToolBar &bars[], const int endIndex)
{
   if(endIndex < 1)
      return 0.0;
   int start = MathMax(1, endIndex - 13);
   double sum = 0.0;
   int cnt = 0;
   for(int i = start; i <= endIndex; i++)
   {
      double prevClose = bars[i - 1].close;
      double tr = MathMax(bars[i].high - bars[i].low,
                   MathMax(MathAbs(bars[i].high - prevClose), MathAbs(bars[i].low - prevClose)));
      sum += tr;
      cnt++;
   }
   return cnt > 0 ? sum / cnt : 0.0;
}

string RtFvgStateText(const ENUM_ABF_FVG_STATE state)
{
   if(state == ABF_FVG_PARTIALLY)
      return "PartiallyFilled";
   if(state == ABF_FVG_TESTED)
      return "Tested";
   return "Fresh";
}

string RtFvgTooltip(const string grade, const int total, const int d, const int v,
                    const int ctx, const int str, const string state)
{
   return "FVG Quality Score: " + IntegerToString(total) + "/100 (" + grade + ")\n" +
          "Displacement: " + IntegerToString(d) + "/25\n" +
          "Volume Delta: " + IntegerToString(v) + "/25\n" +
          "Contextual: " + IntegerToString(ctx) + "/25\n" +
          "Structural: " + IntegerToString(str) + "/25\n" +
          "State: " + state;
}

// R-27 bounded proxies: V exact; D/C/S non-parity proxy values; display filter residual accepted.
void RtFvgScoreProxy(ToolBar &bars[], const int c, const FvgZone &zone, int &d, int &v,
                     int &ctx, int &str)
{
   int a = c - 2;
   int b = c - 1;
   v = FvgVolumeDelta(bars, a, b);
   double atr = RtFvgAtrProxy(bars, c);
   double range = zone.top - zone.bottom;
   double ratio = atr > 0.0 ? range / atr : 0.0;
   d = FvgBoundedComponentProxy((int)MathRound(12.0 + MathMin(13.0, ratio * 8.0)));
   double volRatio = 1.0;
   if(b >= 19)
   {
      double sum = 0.0;
      for(int k = b - 19; k <= b; k++)
         sum += (double)bars[k].tick_volume;
      double mean = sum / 20.0;
      if(mean > 0.0)
         volRatio = (double)bars[b].tick_volume / mean;
   }
   ctx = FvgBoundedComponentProxy((int)MathRound(3.0 + MathMin(8.0, volRatio * 3.0)));
   double body = MathAbs(bars[c].close - bars[c].open);
   double barRange = bars[c].high - bars[c].low;
   double bodyRatio = barRange > 0.0 ? body / barRange : 0.0;
   str = FvgBoundedComponentProxy((int)MathRound(8.0 + MathMin(16.0, ratio * 6.0 + bodyRatio * 4.0)));
}

void RtToolDrawFvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 5000, bars))
      return;
   int n = ArraySize(bars);
   int snapshot = n - 1;
   int candidates[];
   int candCount = RtFvgLast200Candidates(bars, candidates);
   double current = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double nearestAbove = 0.0;
   int build = (int)TerminalInfoInteger(TERMINAL_BUILD);
   for(int k = 0; k < candCount; k++)
   {
      int c = candidates[k];
      FvgZone zone;
      if(!FvgDetectAt(bars, c, snapshot, zone))
         continue;
      // shortcut: R-27 residual display filter; empirical width/body fit (capture004), not exact reference filter.
      double midRange = bars[c - 1].high - bars[c - 1].low;
      double midBodyRatio = midRange > 0.0 ? MathAbs(bars[c - 1].close - bars[c - 1].open) / midRange : 0.0;
      if(zone.top - zone.bottom < 0.40 || midBodyRatio < 0.50)
         continue;
      double fill = FvgFillRatio(bars, c, zone);
      ENUM_ABF_FVG_STATE state = FvgStateAtPrice(fill, current, zone.top, zone.bottom);
      if(state == ABF_FVG_REMOVED)
         continue;
      int d = 0, v = 0, ctx = 0, str = 0;
      RtFvgScoreProxy(bars, c, zone, d, v, ctx, str);
      int total = FvgTotalScore(d, v, ctx, str);
      bool gradeA = FvgGradeIsA(ctx, str);
      string grade = gradeA ? "A" : "B";
      string stateText = RtFvgStateText(state);
      string tooltip = RtFvgTooltip(grade, total, d, v, ctx, str, stateText);
      long rectCol = gradeA ? (g_rtDarkTheme ? 3888667 : 14412751)
                            : (g_rtDarkTheme ? 6371361 : 16707816);
      long textCol = gradeA ? 6006310 : 16024898;
      if(zone.bottom > current &&
         (nearestAbove == 0.0 || zone.bottom - current < nearestAbove))
         nearestAbove = zone.bottom - current;
      string rName = FvgZoneName(k);
      RtDrawRectObj(chartId, rName, zone.time1, zone.top, zone.time2, zone.bottom, rectCol, false);
      ObjectSetInteger(chartId, rName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, rName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, rName, OBJPROP_TOOLTIP, tooltip);
      string sName = FvgLabelName(k);
      double mid = (zone.top + zone.bottom) / 2.0;
      RtDrawTextObj(chartId, sName, zone.time2, mid, FvgLabelText(grade, total, build), textCol);
      ObjectSetString(chartId, sName, OBJPROP_FONT, "Arial");
      ObjectSetInteger(chartId, sName, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(chartId, sName, OBJPROP_ANCHOR, 1);
      ObjectSetInteger(chartId, sName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, sName, OBJPROP_TOOLTIP, tooltip);
   }
   string dashName = FvgDashName();
   if(ObjectFind(chartId, dashName) < 0)
      ObjectCreate(chartId, dashName, OBJ_LABEL, 0, 0, 0);
   int chartWidth = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_PIXELS, 0);
   ObjectSetInteger(chartId, dashName, OBJPROP_CORNER, CORNER_LEFT_UPPER); ObjectSetInteger(chartId, dashName, OBJPROP_XDISTANCE, chartWidth > 0 ? chartWidth - 12 : 1645);
   ObjectSetInteger(chartId, dashName, OBJPROP_YDISTANCE, 12);
   ObjectSetInteger(chartId, dashName, OBJPROP_ANCHOR, 6);
   ObjectSetString(chartId, dashName, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(chartId, dashName, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, dashName, OBJPROP_COLOR, 16777215);
   string dashText = nearestAbove > 0.0 ? FvgDashText(nearestAbove) : "None active";
   ObjectSetString(chartId, dashName, OBJPROP_TEXT, dashText);
   ObjectSetString(chartId, dashName, OBJPROP_TOOLTIP, ""); ObjectSetInteger(chartId, dashName, OBJPROP_BACK, true);
}

void RtToolDrawIfvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 5000, bars))
      return;
   int n = ArraySize(bars);
   int snapshot = n - 1;
   int candidates[];
   int candCount = RtFvgLast200Candidates(bars, candidates);
   datetime cutoff = bars[MathMax(0, snapshot - 300)].time;
   IfvgZone zones[];
   ArrayResize(zones, 0);
   int count = 0;
   for(int k = 0; k < candCount; k++)
   {
      int c = candidates[k];
      IfvgZone zone;
      if(!IfvgDetect(bars, c, snapshot, zone))
         continue;
      if(zone.time1 < cutoff)
         continue;
      // shortcut: R-28 live display heuristic (inherits bounded FVG filter residual; not an exact formula).
      if(zone.top - zone.bottom < 0.30)
         continue;
      int preTouch = 0;
      for(int j = c + 1; j < zone.inversionIndex; j++)
         if(bars[j].high >= zone.bottom && bars[j].low <= zone.top)
            preTouch++;
      if(preTouch > 20 || zone.retests > 5)
         continue;
      bool wickInvalid = false;
      for(int j = zone.inversionIndex + 1; j <= n - 2; j++)
      {
         if(zone.isBull && bars[j].low < zone.bottom)
         {
            wickInvalid = true;
            break;
         }
         if(!zone.isBull && bars[j].high > zone.top)
         {
            wickInvalid = true;
            break;
         }
      }
      if(wickInvalid)
         continue;
      int d = 0, v = 0, ctx = 0, str = 0;
      FvgZone scoreZone;
      scoreZone.top = zone.top;
      scoreZone.bottom = zone.bottom;
      RtFvgScoreProxy(bars, c, scoreZone, d, v, ctx, str);
      int total = FvgTotalScore(d, v, ctx, str);
      if(total < 41)
         continue;
      if(total < 42 && zone.retests > 0)
         continue;
      ArrayResize(zones, count + 1);
      zones[count] = zone;
      count++;
   }
   for(int a = 1; a < count; a++)
   {
      IfvgZone key = zones[a];
      int k = a - 1;
      while(k >= 0 && zones[k].time1 < key.time1)
      {
         zones[k + 1] = zones[k];
         k--;
      }
      zones[k + 1] = key;
   }
   if(count > 8)
      count = 8;
   int chartPeriodSec = PeriodSeconds(PERIOD_CURRENT);
   datetime t2 = bars[snapshot].time + 40 * chartPeriodSec;
   datetime labelTime = t2 - 36 * chartPeriodSec;
   for(int id = 0; id < count; id++)
   {
      bool bull = zones[id].isBull;
      double top = zones[id].top;
      double bottom = zones[id].bottom;
      long fillCol = bull ? (g_rtDarkTheme ? 3682582 : 15593432) : 14737660;
      long strokeCol = bull ? 10135078 : 5264367;
      string fName = IfvgZoneName(id);
      RtDrawRectObj(chartId, fName, zones[id].time1, top, t2, bottom, fillCol, true);
      ObjectSetInteger(chartId, fName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, fName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, fName, OBJPROP_TOOLTIP,
                      "IFVG " + (bull ? "bullish" : "bearish") + "  " +
                      DoubleToString(bottom, 2) + " - " + DoubleToString(top, 2) +
                      "  (retests " + IntegerToString(zones[id].retests) + ")");
      string oName = IfvgOutlineName(id);
      RtDrawRectObj(chartId, oName, zones[id].time1, top, t2, bottom, strokeCol, false);
      ObjectSetInteger(chartId, oName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, oName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, oName, OBJPROP_TOOLTIP, "\n");
      string mName = IfvgMidName(id);
      RtDrawTrendLine(chartId, mName, zones[id].time1, zones[id].mid, t2, zones[id].mid, strokeCol);
      ObjectSetInteger(chartId, mName, OBJPROP_STYLE, 2);
      ObjectSetInteger(chartId, mName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, mName, OBJPROP_TOOLTIP,
                      "IFVG 50% level  " + DoubleToString(zones[id].mid, 2));
      string lName = IfvgLabelName(id);
      RtDrawTextObj(chartId, lName, labelTime, bull ? bottom : top,
                    IfvgLabelText(bull, zones[id].retests), strokeCol);
      ObjectSetString(chartId, lName, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(chartId, lName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chartId, lName, OBJPROP_ANCHOR, bull ? 2 : 0);
      ObjectSetInteger(chartId, lName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, lName, OBJPROP_TOOLTIP, "\n");
   }
}

#endif // ABF_TOOL_ENGINE_FVG_MQH
