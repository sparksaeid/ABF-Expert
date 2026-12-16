// ABF Expert - Fibonacci seven levels and golden-zone geometry (FR-041, R-18).
#ifndef ABF_FIBONACCI_LEVELS_MQH
#define ABF_FIBONACCI_LEVELS_MQH

const int ABF_FIB_LEVEL_COUNT = 7;

double ToolFibLevelRatio(const int idx)
{
   switch(idx)
   {
      case 0: return 0.000;
      case 1: return 0.236;
      case 2: return 0.382;
      case 3: return 0.500;
      case 4: return 0.618;
      case 5: return 0.786;
      case 6: return 1.000;
   }
   return 0.0;
}

// R-18: high at 0.000, low at 1.000.
double ToolFibLevelPrice(const double high, const double low, const int idx)
{
   double ratio = ToolFibLevelRatio(idx);
   return high + (low - high) * ratio;
}

double ToolFibGoldenZoneLower(const double high, const double low)
{
   return high + (low - high) * 0.618;
}

double ToolFibGoldenZoneUpper(const double high, const double low)
{
   return high + (low - high) * 0.786;
}

#endif // ABF_FIBONACCI_LEVELS_MQH
