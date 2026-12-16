// ABF Expert - Ichimoku formulas, displacement and cloud blend (FR-052; R-24/R-21).
#ifndef ABF_ICHIMOKU_MATH_MQH
#define ABF_ICHIMOKU_MATH_MQH

#include "ToolBase.mqh"

double IchimokuMidPrice(ToolBar &bars[], const int endIndex, const int period)
{
   if(period <= 0 || endIndex < period - 1 || endIndex >= ArraySize(bars))
      return 0.0;
   double hi = bars[endIndex - period + 1].high;
   double lo = bars[endIndex - period + 1].low;
   for(int i = endIndex - period + 2; i <= endIndex; i++)
   {
      hi = MathMax(hi, bars[i].high);
      lo = MathMin(lo, bars[i].low);
   }
   return (hi + lo) / 2.0;
}

double IchimokuSpanA(const double tenkan, const double kijun)
{
   return (tenkan + kijun) / 2.0;
}

double IchimokuChikouPrice(const double &closes[], const int index, const int kijun)
{
   if(index < 0 || index + kijun >= ArraySize(closes))
      return 0.0;
   return closes[index + kijun];
}

int IchimokuBlendChannel(const int alphaPct, const int inputChannel, const int backgroundChannel)
{
   double alpha = (double)alphaPct / 100.0;
   return (int)MathRound(alpha * inputChannel + (1.0 - alpha) * backgroundChannel);
}

long IchimokuBlendColor(const int alphaPct, const long inputColor, const long backgroundColor)
{
   int r = IchimokuBlendChannel(alphaPct, (int)(inputColor & 0xFF), (int)(backgroundColor & 0xFF));
   int g = IchimokuBlendChannel(alphaPct, (int)((inputColor >> 8) & 0xFF), (int)((backgroundColor >> 8) & 0xFF));
   int b = IchimokuBlendChannel(alphaPct, (int)((inputColor >> 16) & 0xFF), (int)((backgroundColor >> 16) & 0xFF));
   return (long)r | ((long)g << 8) | ((long)b << 16);
}

#endif // ABF_ICHIMOKU_MATH_MQH
