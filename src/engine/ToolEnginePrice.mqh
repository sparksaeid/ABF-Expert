// ABF Expert - runtime price-action renderers: structure and order blocks subset.
// Uses contract math/names; exact OB selection/score/grade stay bounded residuals (FR-045/046).
#ifndef ABF_TOOL_ENGINE_PRICE_MQH
#define ABF_TOOL_ENGINE_PRICE_MQH

#include "../tools/Structure.mqh"
#include "../tools/OrderBlock.mqh"
#include "../tools/OrderBlockScore.mqh"

void RtToolDrawStructure(const long chartId)
{
   for(int k = ObjectsTotal(chartId) - 1; k >= 0; k--)
   {
      string nm = ObjectName(chartId, k);
      if(StringFind(nm, "ABFSTR") == 0)
         ObjectDelete(chartId, nm);
   }
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 1200, bars))
      return;
   int n = ArraySize(bars);
   if(n < 80)
      return;
   int lastClosed = n - 2;
   int wing = StructurePivotWing();
   bool trendBull = StructureInitialTrendBullish();
   int eventIdx = 0;
   for(int i = wing; i <= lastClosed - wing && eventIdx < 200; i++)
   {
      bool isHigh = ToolStrictFractalHigh(bars, i, wing);
      bool isLow = ToolStrictFractalLow(bars, i, wing);
      for(int side = 0; side < 2 && eventIdx < 200; side++)
      {
         if(side == 0 && !isHigh)
            continue;
         if(side == 1 && !isLow)
            continue;
         bool pivotHigh = side == 0;
         int breakIdx = StructureFindBreakBar(bars, i, pivotHigh);
         if(breakIdx < 0 || breakIdx > lastClosed)
            continue;
         bool breakBull = pivotHigh;
         bool newTrend = false;
         string kind = StructureClassify(trendBull, breakBull, newTrend);
         trendBull = newTrend;
         bool wanted = (kind == "BOS" && g_rtBosOn) || (kind == "CHoCH" && g_rtChochOn);
         if(wanted)
         {
            double price = pivotHigh ? bars[i].high : bars[i].low;
            long lineCol = breakBull ? (g_rtDarkTheme ? 7457838 : 8493320)
                                     : (g_rtDarkTheme ? 3951847 : 4536050);
            string lineName = StructureLineName(eventIdx);
            RtDrawTrendLine(chartId, lineName, bars[i].time, price, bars[breakIdx].time, price, lineCol);
            ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, kind == "BOS" ? 1 : 0);
            ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, kind == "BOS" ? 1 : 2);
            ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP,
                            kind + (breakBull ? " bullish  @ " : " bearish  @ ") +
                            DoubleToString(price, 2));
            datetime midTime = bars[i].time + (bars[breakIdx].time - bars[i].time) / 2;
            string textName = StructureTextName(eventIdx);
            RtDrawTextObj(chartId, textName, midTime, price, kind, lineCol);
            ObjectSetString(chartId, textName, OBJPROP_FONT, "Segoe UI Semibold");
            ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
            ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, breakBull ? 3 : 7);
            ObjectSetInteger(chartId, textName, OBJPROP_WIDTH, 1);
            ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "\n");
         }
         eventIdx++;
      }
   }
}

void RtToolDrawOrderBlocks(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 1000, bars))
      return;
   int n = ArraySize(bars);
   if(n < 120)
      return;
   int lastClosed = n - 2;
   datetime activeEnd = bars[n - 1].time + PeriodSeconds(PERIOD_CURRENT);
   int wing = 5;
   int buyCount = 0;
   int sellCount = 0;
   int id = 0;
   for(int i = lastClosed - wing; i >= wing && (buyCount < 3 || sellCount < 3); i--)
   {
      bool isHigh = ToolStrictFractalHigh(bars, i, wing);
      bool isLow = ToolStrictFractalLow(bars, i, wing);
      for(int side = 0; side < 2; side++)
      {
         if(side == 0 && !isLow)
            continue;
         if(side == 1 && !isHigh)
            continue;
         bool isBuy = side == 0;
         if(isBuy && buyCount >= 3)
            continue;
         if(!isBuy && sellCount >= 3)
            continue;
         int breakIdx = StructureFindBreakBar(bars, i, !isBuy);
         if(breakIdx < 0 || breakIdx > lastClosed)
            continue;
         int anchorIdx = i;
         for(int k = i; k <= breakIdx; k++)
         {
            if(isBuy)
            {
               if(bars[k].low < bars[anchorIdx].low)
                  anchorIdx = k;
            }
            else
            {
               if(bars[k].high > bars[anchorIdx].high)
                  anchorIdx = k;
            }
         }
         bool fractal = isBuy ? ToolStrictFractalLow(bars, anchorIdx, 6)
                              : ToolStrictFractalHigh(bars, anchorIdx, 6);
         if(!ObMemberInvariants(i, anchorIdx, breakIdx, fractal))
            continue;
         double top = bars[anchorIdx].high;
         double bottom = bars[anchorIdx].low;
         if(top <= bottom)
            continue;
         int touches = 0;
         bool broken = false;
         bool inTouch = false;
         int crossIdx = -1;
         double volSum = 0.0;
         int volCount = 0;
         for(int k = anchorIdx; k <= breakIdx; k++)
         {
            volSum += (double)bars[k].tick_volume;
            volCount++;
         }
         for(int j = breakIdx + 1; j <= lastClosed; j++)
         {
            bool touch = bars[j].high >= bottom && bars[j].low <= top;
            if(touch && !inTouch)
               touches++;
            inTouch = touch;
            if(crossIdx < 0 && ((isBuy && bars[j].low <= bottom) || (!isBuy && bars[j].high >= top)))
               crossIdx = j;
            if(isBuy && bars[j].close < bottom)
               broken = true;
            if(!isBuy && bars[j].close > top)
               broken = true;
         }
         double avgVol = volCount > 0 ? volSum / volCount : 0.0;
         double ratio = avgVol > 0.0 ? (double)bars[anchorIdx].tick_volume / avgVol : 1.0;
         int score = ObBoundedScoreCandidate(avgVol, ratio);
         string grade = ObBoundedGradeCandidate(score);
         string state = ObStateText(touches, broken);
         long zoneCol = isBuy ? 1535503 : 15277667;
         long textCol = 16777215;
         string zoneName = ObZoneName(id);
         datetime t1 = bars[anchorIdx].time;
         datetime t2 = crossIdx >= 0 ? bars[crossIdx].time : activeEnd;
         RtDrawRectObj(chartId, zoneName, t1, top, t2, bottom, zoneCol, false);
         ObjectSetInteger(chartId, zoneName, OBJPROP_STYLE, 0);
         ObjectSetInteger(chartId, zoneName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, zoneName, OBJPROP_TOOLTIP, "");
         string midName = ObMidName(id);
         double mid = ObMidPrice(top, bottom);
         RtDrawTrendLine(chartId, midName, t1, mid, t2, mid, textCol);
         ObjectSetInteger(chartId, midName, OBJPROP_STYLE, 2);
         ObjectSetInteger(chartId, midName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, midName, OBJPROP_TOOLTIP, "");
         string textName = ObTextName(id);
         string text = ObTextPattern(isBuy ? "BUY" : "SELL", grade, score, state);
         datetime textTime = t1 + (datetime)(((long)(t2 - t1) * 2) / 3);
         double textPrice = mid + 0.25 * (top - bottom);
         RtDrawTextObj(chartId, textName, textTime, textPrice, text, textCol);
         ObjectSetString(chartId, textName, OBJPROP_FONT, "Tahoma");
         ObjectSetInteger(chartId, textName, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(chartId, textName, OBJPROP_ANCHOR, 8);
         ObjectSetInteger(chartId, textName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(chartId, textName, OBJPROP_STYLE, 0);
         ObjectSetString(chartId, textName, OBJPROP_TOOLTIP, "");
         id++;
         if(isBuy)
            buyCount++;
         else
            sellCount++;
      }
   }
}

#endif // ABF_TOOL_ENGINE_PRICE_MQH
