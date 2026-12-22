// ABF Expert - runtime overlay renderers: key levels subset (FR-050).
// Uses contract names/math; exact reference selection/fit remains a parity gate.
#ifndef ABF_TOOL_ENGINE_OVERLAY_MQH
#define ABF_TOOL_ENGINE_OVERLAY_MQH

#include "../tools/KeyLevels.mqh"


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
   if(tf == PERIOD_H1)
   {
      KeyLevelH1Entry entries[];
      int count = KeyLevelsCollectH1(chartId, entries);
      datetime t2 = KeyLevelsRightEdgeTime(chartId);
      for(int i = 0; i < count; i++)
      {
         string lineName = KeyLevelsLineName(tf, i);
         long col = KeyLevelsH1Color(entries[i].label);
         RtDrawTrendLine(chartId, lineName, entries[i].time, entries[i].price, t2, entries[i].price, col);
         ObjectSetInteger(chartId, lineName, OBJPROP_RAY_RIGHT, false);
         ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, KeyLevelsH1Style(entries[i].label));
         ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, lineName, OBJPROP_TOOLTIP,
                         entries[i].tooltip + "  " + DoubleToString(entries[i].price, 2));
      }
      for(int j = 0; j < count; j++)
      {
         string labelName = KeyLevelsTextName(tf, j);
         RtDrawTextObj(chartId, labelName, t2, entries[j].price, entries[j].label,
                       KeyLevelsH1Color(entries[j].label));
         ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI");
         ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(chartId, labelName, OBJPROP_ANCHOR, 4);
         ObjectSetString(chartId, labelName, OBJPROP_TOOLTIP, "\n");
      }
      return;
   }
   int lines = KeyLevelsLineCount(tf);
   int labels = KeyLevelsLabelCount(tf);
   double pmh = 0.0, pwh = 0.0, pdh = 0.0, pwl = 0.0, pdl = 0.0, pml = 0.0;
   RtKeyLevelsRanges(pmh, pwh, pdh, pwl, pdl, pml);
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime today = StructToTime(dt);
   datetime prevDay = today - 86400;
   double prices[8];
   double labelPrices[8];
   datetime lineTimes[8];
   datetime t1 = TimeCurrent() - 30 * 86400;
   datetime t2 = TimeCurrent() + 2 * 86400;
   double asiaH = RtKeyLevelSessionPrice(prevDay, 2, 11, true, pdh);
   double lonH = RtKeyLevelSessionPrice(prevDay, 10, 19, true, pdh);
   double nyH = RtKeyLevelSessionPrice(prevDay, 15, 24, true, pdh);
   prices[0] = pmh; prices[1] = pwh; prices[2] = pdh; prices[3] = asiaH;
   prices[4] = lonH; prices[5] = nyH; prices[6] = pwl; prices[7] = pml;
   for(int i = 0; i < 8; i++) lineTimes[i] = t1;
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
   for(int i = 0; i < lines; i++)
   {
      string lineName = KeyLevelsLineName(tf, i);
      RtDrawTrendLine(chartId, lineName, lineTimes[i], prices[i], t2, prices[i], KeyLevelsColor(tf, i));
      ObjectSetInteger(chartId, lineName, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(chartId, lineName, OBJPROP_STYLE, KeyLevelsStyle(tf, i));
      ObjectSetInteger(chartId, lineName, OBJPROP_WIDTH, 1);
   }
   for(int j = 0; j < labels; j++)
   {
      string labelName = KeyLevelsTextName(tf, j);
      RtDrawTextObj(chartId, labelName, t2 - 86400, labelPrices[j],
                    KeyLevelsLabel(tf, j), KeyLevelsColor(tf, j));
      ObjectSetString(chartId, labelName, OBJPROP_FONT, "Arial");
      ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 9);
   }
}

#endif // ABF_TOOL_ENGINE_OVERLAY_MQH
