// ABF Expert - FVG volume-delta exact component and grade rule; D/C/S explicitly bounded (FR-044).
#ifndef ABF_FVG_SCORE_MQH
#define ABF_FVG_SCORE_MQH

#include "Fvg.mqh"

// R-27b exact V (41/41): R20=tick_volume[b]/SMA20 ending at b inclusive; base 12/14/17/20
// at <1.0 / <1.5 / <2.0 / >=2.0; +5 iff vol[prev]<vol[a]<vol[b]; V=min(25,base+bonus).
int FvgVolumeDelta(ToolBar &bars[], const int aIndex, const int bIndex)
{
   int start = bIndex - 19;
   if(start < 0 || bIndex < 0 || bIndex >= ArraySize(bars) || aIndex < 0)
      return 0;
   double sum = 0.0;
   for(int i = start; i <= bIndex; i++)
      sum += (double)bars[i].tick_volume;
   double mean = sum / 20.0;
   if(mean <= 0.0)
      return 0;
   double r20 = (double)bars[bIndex].tick_volume / mean;
   int base = 20;
   if(r20 < 1.0)
      base = 12;
   else if(r20 < 1.5)
      base = 14;
   else if(r20 < 2.0)
      base = 17;
   int bonus = 0;
   if(bIndex - 1 >= 0 && aIndex - 1 >= 0 &&
      bars[bIndex - 1].tick_volume < bars[aIndex].tick_volume &&
      bars[aIndex].tick_volume < bars[bIndex].tick_volume)
      bonus = 5;
   return MathMin(25, base + bonus);
}

// Grade A iff C>=12 AND S>=12 else B (old 41/41 fit S>=15; capture005 adds A with S=12 and B with S=10 at C=12);
// D/C/S exact formulas remain bounded (R-27).
bool FvgGradeIsA(const int contextual, const int structural)
{
   return contextual >= 12 && structural >= 12;
}

int FvgTotalScore(const int displacement, const int volumeDelta, const int contextual, const int structural)
{
   return displacement + volumeDelta + contextual + structural;
}

// Bounded non-parity proxies (R-27): never claim exact D/C/S parity.
int FvgBoundedComponentProxy(const int componentInput)
{
   return MathMin(25, MathMax(0, componentInput));
}

string FvgBoundedResiduals()
{
   return "R-27 bounded: D/C/S component formulas, residual display filter, DASH numeric value";
}

#endif // ABF_FVG_SCORE_MQH
