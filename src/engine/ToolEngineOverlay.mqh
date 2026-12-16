// ABF Expert - runtime overlay renderers: trendlines and key levels subset.
// Uses contract names/math; exact reference selection/fit remains a parity gate (FR-039, FR-050).
#ifndef ABF_TOOL_ENGINE_OVERLAY_MQH
#define ABF_TOOL_ENGINE_OVERLAY_MQH

#include "../tools/TrendlineFit.mqh"
#include "../tools/Trendlines.mqh"
#include "../tools/KeyLevels.mqh"

bool RtTrendlinePairValid(ToolBar &bars[], const int i1, const int i2, const int lastClosed,
                          const double p1, const double p2, const bool resistance,
                          const double tolerance)
{
   for(int k = i1 + 1; k <= lastClosed; k++)
   {
      double line = ToolTrendlinePriceAt(p1, p2, i1, i2, k);
      if(resistance)
      {
         if(bars[k].high - line > 2.0 * tolerance)
            return false;
         if(k > i2 && bars[k].close > line)
            return false;
      }
      else
      {
         if(line - bars[k].low > 2.0 * tolerance)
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
      if(!ToolTrendlineAgeValid(lastClosed, pivIdx[a]))
         continue;
      for(int b = a + 1; b < nPiv; b++)
      {
         if(!ToolTrendlineAgeValid(lastClosed, pivIdx[b]))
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
         if(bestI1 >= 0 && !ToolTrendlineBetter(touches, pivIdx[b], bestTouch, bestA2))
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

void RtToolDrawTrendlines(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 600, bars))
      return;
   int lastClosed = ArraySize(bars) - 2;
   ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)Period();
   string tfName = ToolTfName(tf);
   if(tfName == "")
      tfName = EnumToString(tf);
   for(int side = 0; side < 2; side++)
   {
      bool resistance = side == 0;
      int i1 = -1, i2 = -1, touches = 0;
      double p1 = 0.0, p2 = 0.0;
      if(!RtTrendlineSelect(bars, lastClosed, resistance, i1, i2, p1, p2, touches))
         continue;
      long lineCol = resistance ? (g_rtDarkTheme ? 3951847 : 4536050)
                                : (g_rtDarkTheme ? 7457838 : 8493320);
      string name = ToolTrendlineName(tf, resistance);
      RtDrawTrendLine(chartId, name, bars[i1].time, p1, bars[i2].time, p2, lineCol);
      ObjectSetInteger(chartId, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 2);
      if(ToolTrendlinesShowTouches())
      {
         string labelName = name + "_T";
         RtDrawTextObj(chartId, labelName, bars[i2].time, p2,
                       ToolTrendlinesRowLabel(resistance, tfName, touches), lineCol);
         ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI Semibold");
         ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 9);
         ObjectSetInteger(chartId, labelName, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      }
   }
}

double RtKeyLevelSessionPrice(const datetime dayStart, const int fromHour, const int toHour,
                              const bool wantHigh, const double fallback)
{
   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_H1, 0, 240, rates);
   if(copied <= 0)
      return fallback;
   double best = fallback;
   bool found = false;
   for(int i = 0; i < copied; i++)
   {
      datetime t = rates[i].time;
      if(t < dayStart || t >= dayStart + 86400)
         continue;
      MqlDateTime dt;
      TimeToStruct(t, dt);
      if(dt.hour < fromHour || dt.hour >= toHour)
         continue;
      double v = wantHigh ? rates[i].high : rates[i].low;
      if(!found || (wantHigh ? (v > best) : (v < best)))
      {
         best = v;
         found = true;
      }
   }
   return best;
}

void RtKeyLevelsRanges(double &pmh, double &pwh, double &pdh, double &pwhLow, double &pdl,
                       double &pml)
{
   MqlRates daily[];
   int copied = CopyRates(_Symbol, PERIOD_D1, 0, 80, daily);
   if(copied <= 0)
   {
      double price = iClose(_Symbol, PERIOD_CURRENT, 1);
      pmh = price; pwh = price; pdh = price; pwhLow = price; pdl = price; pml = price;
      return;
   }
   ArraySetAsSeries(daily, false);
   datetime now = TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now, dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime today = StructToTime(dt);
   datetime weekStart = today - ((dt.day_of_week + 6) % 7) * 86400;
   datetime prevWeekStart = weekStart - 7 * 86400;
   MqlDateTime md;
   TimeToStruct(today, md);
   datetime monthStart = today - (md.day - 1) * 86400;
   MqlDateTime prevMd = md;
   prevMd.day = 1; prevMd.hour = 0; prevMd.min = 0; prevMd.sec = 0;
   if(prevMd.mon > 1)
      prevMd.mon -= 1;
   else
   {
      prevMd.mon = 12;
      prevMd.year -= 1;
   }
   datetime prevMonthStart = StructToTime(prevMd);
   bool foundDay = false, foundWeek = false, foundWeekLow = false, foundMonth = false, foundMonthLow = false;
   for(int i = 0; i < copied; i++)
   {
      datetime t = daily[i].time;
      if(t >= prevWeekStart && t < weekStart)
      {
         if(!foundWeek) { pwh = daily[i].high; foundWeek = true; }
         else pwh = MathMax(pwh, daily[i].high);
         if(!foundWeekLow) { pwhLow = daily[i].low; foundWeekLow = true; }
         else pwhLow = MathMin(pwhLow, daily[i].low);
      }
      if(t >= prevMonthStart && t < monthStart)
      {
         if(!foundMonth) { pmh = daily[i].high; foundMonth = true; }
         else pmh = MathMax(pmh, daily[i].high);
         if(!foundMonthLow) { pml = daily[i].low; foundMonthLow = true; }
         else pml = MathMin(pml, daily[i].low);
      }
      if(t >= today - 1 * 86400 && t < today)
      {
         if(!foundDay) { pdh = daily[i].high; pdl = daily[i].low; foundDay = true; }
      }
   }
   if(!foundDay)
   {
      double fb = iClose(_Symbol, PERIOD_CURRENT, 1);
      pdh = fb; pdl = fb;
   }
   if(!foundWeek) pwh = pdh;
   if(!foundWeekLow) pwhLow = pdl;
   if(!foundMonth) pmh = pdh;
   if(!foundMonthLow) pml = pdl;
}

void RtToolDrawKeyLevels(const long chartId)
{
   ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)Period();
   if(!KeyLevelsDraws(tf))
      return;
   int lines = KeyLevelsLineCount(tf);
   int labels = KeyLevelsLabelCount(tf);
   double pmh = 0.0, pwh = 0.0, pdh = 0.0, pwl = 0.0, pdl = 0.0, pml = 0.0;
   RtKeyLevelsRanges(pmh, pwh, pdh, pwl, pdl, pml);
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime today = StructToTime(dt);
   datetime prevDay = today - 86400;
   double asiaH = RtKeyLevelSessionPrice(prevDay, 2, 11, true, pdh);
   double lonH = RtKeyLevelSessionPrice(prevDay, 10, 19, true, pdh);
   double lonL = RtKeyLevelSessionPrice(prevDay, 10, 19, false, pdl);
   double nyH = RtKeyLevelSessionPrice(prevDay, 15, 24, true, pdh);
   double asiaL = RtKeyLevelSessionPrice(prevDay, 2, 11, false, pdl);
   double prices[8];
   double labelPrices[8];
   if(tf == PERIOD_H1)
   {
      prices[0] = pdh; prices[1] = nyH; prices[2] = lonH; prices[3] = lonL; prices[4] = asiaL;
      for(int i = 0; i < labels; i++)
         labelPrices[i] = prices[i];
   }
   else
   {
      prices[0] = pmh; prices[1] = pwh; prices[2] = pdh; prices[3] = asiaH;
      prices[4] = lonH; prices[5] = nyH; prices[6] = pwl; prices[7] = pml;
      if(tf == PERIOD_H4)
      {
         labelPrices[0] = pmh; labelPrices[1] = pwh; labelPrices[2] = pdh;
         labelPrices[3] = lonH; labelPrices[4] = pwl; labelPrices[5] = pml;
      }
      else
      {
         labelPrices[0] = pmh; labelPrices[1] = pwh; labelPrices[2] = nyH;
         labelPrices[3] = pwl; labelPrices[4] = pml;
      }
   }
   datetime t1 = TimeCurrent() - 30 * 86400;
   datetime t2 = TimeCurrent() + 2 * 86400;
   for(int i = 0; i < lines; i++)
   {
      string lineName = KeyLevelsLineName(tf, i);
      RtDrawTrendLine(chartId, lineName, t1, prices[i], t2, prices[i], KeyLevelsColor(tf, i));
      ObjectSetInteger(chartId, lineName, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, KeyLevelsStyle(tf, i));
      ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 1);
   }
   for(int j = 0; j < labels; j++)
   {
      string labelName = KeyLevelsTextName(tf, j);
      string text = KeyLevelsLabel(tf, j);
      RtDrawTextObj(chartId, labelName, t2 - 86400, labelPrices[j], text, KeyLevelsColor(tf, j));
      ObjectSetString(chartId, labelName, OBJPROP_FONT, "Arial");
      ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 9);
   }
}

#endif // ABF_TOOL_ENGINE_OVERLAY_MQH
