// ABF Expert - Key Levels timeframe-gated sets, styles and colors (FR-050; R-19).
#ifndef ABF_KEY_LEVELS_DATA_MQH
#define ABF_KEY_LEVELS_DATA_MQH

int KeyLevelsLineCount(const ENUM_TIMEFRAMES tf)
{
   if(tf == PERIOD_H1)
      return 5;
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
         case 2: return "Lon H";
         case 3: return "Lon L";
         case 4: return "Asia L";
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

#endif // ABF_KEY_LEVELS_DATA_MQH
