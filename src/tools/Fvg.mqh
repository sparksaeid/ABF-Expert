// ABF Expert - FVG M1 3-bar detection, bounds, fill state, labels and DASH format (FR-044, R-27).
#ifndef ABF_FVG_MQH
#define ABF_FVG_MQH

#include "ToolBase.mqh"

struct FvgZone
{
   bool isBull;
   double top;
   double bottom;
   datetime time1;
   datetime time2;
   int patternIndex;
};

bool FvgDetectAt(ToolBar &bars[], const int i, const int lastIndex, FvgZone &zone)
{
   if(i < 2 || i >= ArraySize(bars) || lastIndex < i || lastIndex >= ArraySize(bars))
      return false;
   int a = i - 2;
   int c = i;
   if(bars[c].low > bars[a].high)
   {
      zone.isBull = true;
      zone.top = bars[c].low;
      zone.bottom = bars[a].high;
   }
   else if(bars[c].high < bars[a].low)
   {
      zone.isBull = false;
      zone.top = bars[a].low;
      zone.bottom = bars[c].high;
   }
   else
      return false;
   zone.time1 = bars[a].time;
   zone.time2 = bars[lastIndex].time + 20 * PeriodSeconds(PERIOD_CURRENT);
   zone.patternIndex = c;
   return true;
}

// Fill after c: bull (top - min low later)/(top-bottom); bear mirror (max high later - bottom)/range.
double FvgFillRatio(ToolBar &bars[], const int cIndex, const FvgZone &zone)
{
   double range = zone.top - zone.bottom;
   if(range <= 0.0 || cIndex + 1 >= ArraySize(bars))
      return 0.0;
   if(zone.isBull)
   {
      double minLow = bars[cIndex + 1].low;
      for(int i = cIndex + 2; i < ArraySize(bars); i++)
         minLow = MathMin(minLow, bars[i].low);
      return (zone.top - minLow) / range;
   }
   double maxHigh = bars[cIndex + 1].high;
   for(int i = cIndex + 2; i < ArraySize(bars); i++)
      maxHigh = MathMax(maxHigh, bars[i].high);
   return (maxHigh - zone.bottom) / range;
}

enum ENUM_ABF_FVG_STATE
{
   ABF_FVG_REMOVED = -1,
   ABF_FVG_FRESH = 0,
   ABF_FVG_TESTED = 1,
   ABF_FVG_PARTIALLY = 2
};

// Live reference evidence (R6/cap4/cap5/old C003): Fresh if never penetrated (fill<=0),
// PartiallyFilled while current bid is inside the zone, Tested after a prior touch, removed at fill>=1.
ENUM_ABF_FVG_STATE FvgStateAtPrice(const double fill, const double price, const double top, const double bottom)
{
   if(fill >= 1.0)
      return ABF_FVG_REMOVED;
   if(fill <= 0.0)
      return ABF_FVG_FRESH;
   if(price >= bottom && price <= top)
      return ABF_FVG_PARTIALLY;
   return ABF_FVG_TESTED;
}

string FvgZoneName(const int id) { return "FVGQS_MT5_R_" + IntegerToString(id); }
string FvgLabelName(const int id) { return "FVGQS_MT5_S_" + IntegerToString(id); }
string FvgDashName() { return "FVGQS_MT5_DASH"; }

// Build 6380: "A 67"; build 6410: two leading spaces "  A 58".
string FvgLabelText(const string grade, const int suffix, const int build)
{
   string base = grade + " " + IntegerToString(suffix);
   return build >= 6410 ? "  " + base : base;
}

string FvgDashText(const double distance)
{
   return "? " + DoubleToString(distance, 2) + " away";
}

string FvgTooltipTemplate()
{
   return "FVG Quality Score: {total}/100 ({grade})\nDisplacement: {D}/25\nVolume Delta: {V}/25\nContextual: {C}/25\nStructural: {S}/25\nState: {state}";
}

#endif // ABF_FVG_MQH
