// ABF Expert - Wilder RSI(14) and strict +/-5 pivots (FR-048, R-22).
#ifndef ABF_RSI_MATH_MQH
#define ABF_RSI_MATH_MQH

#include "ToolBase.mqh"

// Wilder RSI(14) at index endIndex using closes[0..endIndex]; simple average for first 14.
double RsiWilder14(const double &closes[], const int endIndex, const int period = 14)
{
   if(endIndex < period || endIndex >= ArraySize(closes) || period <= 0)
      return 0.0;
   double gain = 0.0;
   double loss = 0.0;
   for(int i = endIndex - period + 1; i <= endIndex; i++)
   {
      double diff = closes[i] - closes[i - 1];
      if(diff > 0.0)
         gain += diff;
      else
         loss -= diff;
   }
   double avgGain = gain / period;
   double avgLoss = loss / period;
   if(avgLoss == 0.0)
      return avgGain == 0.0 ? 50.0 : 100.0;
   double rs = avgGain / avgLoss;
   return 100.0 - 100.0 / (1.0 + rs);
}

bool RsiStrictPivotHigh(ToolBar &bars[], const int index, const int wing = 5)
{
   return ToolStrictFractalHigh(bars, index, wing);
}

bool RsiStrictPivotLow(ToolBar &bars[], const int index, const int wing = 5)
{
   return ToolStrictFractalLow(bars, index, wing);
}

// Three consecutive pivot highs with strictly higher prices and strictly lower RSI (bear),
// or pivot lows with strictly lower prices and strictly higher RSI (bull).
bool RsiBearTriplet(const double &p[], const int &rsi[])
{
   return p[2] > p[1] && p[1] > p[0] && rsi[2] < rsi[1] && rsi[1] < rsi[0];
}

bool RsiBullTriplet(const double &p[], const int &rsi[])
{
   return p[2] < p[1] && p[1] < p[0] && rsi[2] > rsi[1] && rsi[1] > rsi[0];
}

#endif // ABF_RSI_MATH_MQH
