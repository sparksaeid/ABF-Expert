// ABF Expert - IFVG inversion, invalidation, retests and four-object zones (FR-044, R-28).
#ifndef ABF_IFVG_MQH
#define ABF_IFVG_MQH

#include "Fvg.mqh"

struct IfvgZone
{
   bool isBull;
   double top;
   double bottom;
   datetime time1;
   datetime time2;
   double mid;
   int retests;
   int zoneIndex;
   int inversionIndex;
};

bool IfvgDetect(ToolBar &bars[], const int fvgIndex, const int lastClosedIndex, IfvgZone &zone)
{
   FvgZone original;
   if(!FvgDetectAt(bars, fvgIndex, lastClosedIndex, original))
      return false;
   bool originalBull = original.isBull;
   // Original bear gap (bull=false) -> bullish IFVG on close > top; original bull -> bearish on close < bottom.
   int inversion = -1;
   for(int j = fvgIndex + 1; j <= lastClosedIndex; j++)
   {
      if(!originalBull && bars[j].close > original.top)
      {
         inversion = j;
         break;
      }
      if(originalBull && bars[j].close < original.bottom)
      {
         inversion = j;
         break;
      }
   }
   if(inversion < 0)
      return false;
   zone.isBull = !originalBull;
   zone.top = original.top;
   zone.bottom = original.bottom;
   zone.time1 = bars[inversion].time;
   zone.time2 = bars[lastClosedIndex].time + 40 * PeriodSeconds(PERIOD_CURRENT);
   zone.mid = (zone.top + zone.bottom) / 2.0;
   zone.retests = 0;
   zone.zoneIndex = fvgIndex;
   zone.inversionIndex = inversion;
   bool inTouch = false;
   bool invalidated = false;
   for(int j = inversion + 1; j < lastClosedIndex; j++)
   {
      if(zone.isBull && bars[j].close < zone.bottom)
         invalidated = true;
      if(!zone.isBull && bars[j].close > zone.top)
         invalidated = true;
      if(invalidated)
         break;
      bool touch = bars[j].high >= zone.bottom && bars[j].low <= zone.top;
      if(touch && !inTouch)
         zone.retests++;
      inTouch = touch;
   }
   return !invalidated;
}

string IfvgZoneName(const int i) { return "ABFIFVG_F_" + IntegerToString(i); }
string IfvgLabelName(const int i) { return "ABFIFVG_L_" + IntegerToString(i); }
string IfvgMidName(const int i) { return "ABFIFVG_M_" + IntegerToString(i); }
string IfvgOutlineName(const int i) { return "ABFIFVG_O_" + IntegerToString(i); }

string IfvgLabelText(const bool isBull, const int retests)
{
   return (isBull ? "IFVG BULL  |  retests " : "IFVG BEAR  |  retests ") + IntegerToString(retests);
}

#endif // ABF_IFVG_MQH
