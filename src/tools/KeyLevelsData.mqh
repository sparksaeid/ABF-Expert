// ABF Expert - Key Levels timeframe-gated sets, styles and colors (FR-050; R-19).
#ifndef ABF_KEY_LEVELS_DATA_MQH
#define ABF_KEY_LEVELS_DATA_MQH

int KeyLevelsLineCount(const ENUM_TIMEFRAMES tf)
{
   if(tf == PERIOD_H1)
      return 5; // live H1 draws 4 or 5 entries depending on London low availability
   if(tf == PERIOD_H4 || tf == PERIOD_D1)
      return 8;
   return 0; // M1 draws no ABFKL objects (C092/C099; live C003)
}

int KeyLevelsLabelCount(const ENUM_TIMEFRAMES tf)
{
   if(tf == PERIOD_H1)
      return 5;
   if(tf == PERIOD_H4)
      return 6;
   if(tf == PERIOD_D1)
      return 5;
   return 0;
}

bool KeyLevelsDraws(const ENUM_TIMEFRAMES tf)
{
   return KeyLevelsLineCount(tf) > 0;
}

string KeyLevelsLabel(const ENUM_TIMEFRAMES tf, const int index)
{
   if(tf == PERIOD_H1)
   {
      switch(index)
      {
         case 0: return "PDH";
         case 1: return "NY H";
         case 2: return "Asia H";
         case 3: return "Lon H";
         case 4: return "Lon L";
      }
   }
   if(tf == PERIOD_H4)
   {
      switch(index)
      {
         case 0: return "PMH";
         case 1: return "PWH";
         case 2: return "Asia H | PDH";
         case 3: return "Lon H | NY H";
         case 4: return "PWL";
         case 5: return "PML";
      }
   }
   if(tf == PERIOD_D1)
   {
      switch(index)
      {
         case 0: return "PMH";
         case 1: return "PWH";
         case 2: return "Asia H | Lon H | NY H";
         case 3: return "PWL";
         case 4: return "PML";
      }
   }
   return "";
}

// H1: solid 31671 for PDH line, dashed 8222311 others. H4/D1: month 9456261, week 11564591,
// PDH 31671, session 8222311; style 1 for PDH, style 2 for others.
long KeyLevelsColor(const ENUM_TIMEFRAMES tf, const int index)
{
   if(tf == PERIOD_H1)
      return index == 0 ? 31671 : 8222311;
   if(tf == PERIOD_H4 || tf == PERIOD_D1)
   {
      if(index <= 1)
         return 9456261 + index * (11564591 - 9456261);
      if(index == 2)
         return 31671;
      if(index >= 3 && index <= 5)
         return 8222311;
      return 11564591;
   }
   return 0;
}

int KeyLevelsStyle(const ENUM_TIMEFRAMES tf, const int index)
{
   if(tf == PERIOD_H1)
      return index == 0 ? 1 : 2;
   if(tf == PERIOD_H4 || tf == PERIOD_D1)
      return index == 2 ? 1 : 2;
   return 0;
}

struct KeyLevelH1Entry
{
   double price;
   datetime time;
   string label;
   string tooltip;
};

datetime KeyLevelsDayStart()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   return StructToTime(dt);
}

// Last calendar day whose session [open..close) has completed at current server hour.
datetime KeyLevelsLastCompletedDay(const int closeHour)
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int nowHour = dt.hour;
   datetime today = KeyLevelsDayStart();
   return nowHour >= closeHour ? today : today - 86400;
}

double KeyLevelsSessionExtremeTime(const datetime dayStart, const int fromHour, const int toHour,
                                   const bool wantHigh, const double fallback, datetime &outTime)
{
   MqlRates rates[];
   int copied = CopyRates(_Symbol, PERIOD_M15, 0, 960, rates);
   outTime = dayStart;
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
      if(!found || (wantHigh ? v > best : v < best))
      {
         best = v;
         outTime = t;
         found = true;
      }
   }
   return best;
}

// Reference H1 extension follows chart right margin (live 2026-12-22: 4 width/shift samples).
datetime KeyLevelsRightEdgeTime(const long chartId)
{
   int widthBars = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_BARS, 0);
   double shiftPct = ChartGetDouble(chartId, CHART_SHIFT_SIZE, 0);
   int futureBars = (int)MathFloor((double)widthBars * shiftPct / 100.0) - 1;
   if(futureBars < 1)
      futureBars = 1;
   ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)Period();
   return iTime(_Symbol, tf, 0) + futureBars * PeriodSeconds(tf);
}

long KeyLevelsH1Color(const string label)
{
   return label == "PDH" ? 31671 : 8222311;
}

int KeyLevelsH1Style(const string label)
{
   return label == "PDH" ? 1 : 2;
}

// Live H1 reference: PDH + last completed NY/Asia/London highs + London low when below price,
// sorted by price descending. Cross-day high-side/hidden-level edge cases remain bounded.
int KeyLevelsCollectH1(const long chartId, KeyLevelH1Entry &out[])
{
   datetime today = KeyLevelsDayStart();
   datetime prevDay = today - 86400;
   datetime pdhTime = prevDay, nyTime = prevDay, asiaTime = today;
   datetime lonTime = today, lonLowTime = today;
   double pdh = KeyLevelsSessionExtremeTime(prevDay, 0, 24, true, 0.0, pdhTime);
   datetime nyDay = KeyLevelsLastCompletedDay(24);
   double nyH = KeyLevelsSessionExtremeTime(nyDay, 15, 24, true, pdh, nyTime);
   datetime asiaDay = KeyLevelsLastCompletedDay(11);
   double asiaH = KeyLevelsSessionExtremeTime(asiaDay, 2, 11, true, pdh, asiaTime);
   datetime lonDay = KeyLevelsLastCompletedDay(19);
   double lonH = KeyLevelsSessionExtremeTime(lonDay, 10, 19, true, pdh, lonTime);
   double lonL = KeyLevelsSessionExtremeTime(lonDay, 10, 19, false, 1e9, lonLowTime);
   KeyLevelH1Entry entries[5];
   int count = 0;
   entries[count].price = pdh; entries[count].time = pdhTime;
   entries[count].label = "PDH"; entries[count].tooltip = "Previous day high"; count++;
   entries[count].price = nyH; entries[count].time = nyTime;
   entries[count].label = "NY H"; entries[count].tooltip = "Last New York session high"; count++;
   entries[count].price = asiaH; entries[count].time = asiaTime;
   entries[count].label = "Asia H"; entries[count].tooltip = "Last Asia session high"; count++;
   entries[count].price = lonH; entries[count].time = lonTime;
   entries[count].label = "Lon H"; entries[count].tooltip = "Last London session high"; count++;
   double cur = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(cur <= 0.0)
      cur = iClose(_Symbol, PERIOD_CURRENT, 1);
   if(lonL < cur && lonL < 1e8)
   {
      entries[count].price = lonL; entries[count].time = lonLowTime;
      entries[count].label = "Lon L"; entries[count].tooltip = "Last London session low"; count++;
   }
   for(int a = 1; a < count; a++)
   {
      KeyLevelH1Entry key = entries[a];
      int k = a - 1;
      while(k >= 0 && entries[k].price < key.price)
      {
         entries[k + 1] = entries[k];
         k--;
      }
      entries[k + 1] = key;
   }
   ArrayResize(out, count);
   for(int i = 0; i < count; i++)
      out[i] = entries[i];
   return count;
}

#endif // ABF_KEY_LEVELS_DATA_MQH
