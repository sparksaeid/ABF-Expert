// ABF Expert - POC volume-bin attribution algorithm (FR-042, R-26 exact 30/30).
#ifndef ABF_POC_BINS_MQH
#define ABF_POC_BINS_MQH

#include "ToolBase.mqh"

// Equal split of each bar tick_volume among every integer bin its [low, high] covers.
double PocComputePrice(ToolBar &bars[], const int startIndex, const int barsCount, const int bins)
{
   if(barsCount <= 0 || bins <= 0 || startIndex < 0 || startIndex + barsCount > ArraySize(bars))
      return 0.0;
   double lo = bars[startIndex].low;
   double hi = bars[startIndex].high;
   for(int i = startIndex + 1; i < startIndex + barsCount; i++)
   {
      lo = MathMin(lo, bars[i].low);
      hi = MathMax(hi, bars[i].high);
   }
   if(hi <= lo)
      return NormalizeDouble(lo, 2);
   double step = (hi - lo) / (double)bins;
   double volumes[];
   ArrayResize(volumes, bins);
   ArrayInitialize(volumes, 0.0);
   for(int i = startIndex; i < startIndex + barsCount; i++)
   {
      int b0 = (int)MathFloor((bars[i].low - lo) / step);
      int b1 = (int)MathFloor((bars[i].high - lo) / step);
      if(b0 < 0)
         b0 = 0;
      if(b1 > bins - 1)
         b1 = bins - 1;
      if(b1 < b0)
         continue;
      double share = (double)bars[i].tick_volume / (double)(b1 - b0 + 1);
      for(int b = b0; b <= b1; b++)
         volumes[b] += share;
   }
   int best = 0;
   for(int b = 1; b < bins; b++)
      if(volumes[b] > volumes[best])
         best = b;
   return NormalizeDouble(lo + (best + 0.5) * step, 2);
}

#endif // ABF_POC_BINS_MQH
