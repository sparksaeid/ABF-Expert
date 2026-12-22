// ABF Expert - trendline geometry, ATR tolerance and touch counting (FR-039, R-25).
#ifndef ABF_TRENDLINE_FIT_MQH
#define ABF_TRENDLINE_FIT_MQH

#include "ToolBase.mqh"

const int TOOL_TL_TOUCH_WINDOW = 198;

double ToolTrendlinePriceAt(const double p1, const double p2, const int i1, const int i2, const int index)
{
   if(i2 == i1)
      return p1;
   return p1 + (p2 - p1) * ((double)(index - i1) / (double)(i2 - i1));
}

bool ToolTrendlineAnchorsOrdered(const bool resistance, const double p1, const double p2)
{
   if(resistance)
      return p2 < p1;
   return p2 > p1;
}

double ToolTrendlineTolerance(const ENUM_TIMEFRAMES tf, const double atr14)
{
   double factor = 0.16;
   if(tf == PERIOD_M1)
      factor = 0.20;
   else if(tf == PERIOD_H1)
      factor = 0.15;
   return factor * atr14;
}

int ToolTrendlineTouchCount(const double p1, const double p2, const int i1, const int i2,
                            const double &pivotPrices[], const int &pivotIndices[], const int pivotCount,
                            const int lastClosedIndex, const double tolerance)
{
   int touches = 0;
   int windowStart = lastClosedIndex - (TOOL_TL_TOUCH_WINDOW - 1);
   for(int k = 0; k < pivotCount; k++)
   {
      int idx = pivotIndices[k];
      if(idx < windowStart || idx > lastClosedIndex)
         continue;
      double linePrice = ToolTrendlinePriceAt(p1, p2, i1, i2, idx);
      if(MathAbs(pivotPrices[k] - linePrice) <= tolerance)
         touches++;
   }
   return touches;
}

bool ToolTrendlineBetter(const int touches, const int anchor2Index, const double anchor1Price,
                         const int oldTouches, const int oldAnchor2Index, const double oldAnchor1Price)
{
   if(touches != oldTouches)
      return touches > oldTouches;
   if(anchor2Index != oldAnchor2Index)
      return anchor2Index > oldAnchor2Index;
   return anchor1Price > oldAnchor1Price;
}

#endif // ABF_TRENDLINE_FIT_MQH
