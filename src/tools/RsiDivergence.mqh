// ABF Expert - RSI 3-push divergence object names, colors and sub-window (FR-048, R-22).
#ifndef ABF_RSI_DIVERGENCE_MQH
#define ABF_RSI_DIVERGENCE_MQH

#include "RsiMath.mqh"
#include "../core/Inputs.mqh"

string RsiDivPrefix(const bool bull)
{
   return bull ? "PP_RSIDIV_BULL_" : "PP_RSIDIV_BEAR_";
}

string RsiDivLineName(const bool bull, const long thirdPivotEpoch, const int seg)
{
   return RsiDivPrefix(bull) + IntegerToString(thirdPivotEpoch) + "_L" + IntegerToString(seg);
}

string RsiDivLabelName(const bool bull, const long thirdPivotEpoch)
{
   return RsiDivPrefix(bull) + IntegerToString(thirdPivotEpoch) + "_LBL";
}

string RsiDivLabelText(const bool bull)
{
   return bull ? "3-PUSH BULLISH DIV" : "3-PUSH BEARISH DIV";
}

string RsiWindowLabelName(const bool bull, const long thirdPivotEpoch, const int idx)
{
   return RsiDivPrefix(bull) + IntegerToString(thirdPivotEpoch) + "_R" + IntegerToString(idx);
}

string RsiWindowLineName(const bool bull, const long thirdPivotEpoch, const int idx)
{
   return RsiDivPrefix(bull) + IntegerToString(thirdPivotEpoch) + "_RL" + IntegerToString(idx);
}

long RsiDivColor(const bool bull)
{
   return bull ? 8493320 : 4536050;
}

bool RsiShowWindowInput()
{
   return InpShowRSIWindow;
}

// Live capture005/R11 boundary bracket: shown max third-pivot age 226 (capture001),
// excluded ages 286 (R11), 333/459 (capture005) -> 250-bar empirical recency window (bounded).
int RsiRecencyBars()
{
   return 250;
}

// Live capture004: chart-scale 7px vertical label offset (ref offset 0.2448 at price scale ~0.035/px).
// Direct CHART_PRICE scale works for offscreen historical pivots where ChartTimePriceToXY fails.
double RtRsiLabelPrice(const long chartId, const datetime t, const double price, const bool bull)
{
   if(t == 0)
      return price;
   int height = (int)ChartGetInteger(chartId, CHART_HEIGHT_IN_PIXELS, 0);
   double pmin = ChartGetDouble(chartId, CHART_PRICE_MIN, 0);
   double pmax = ChartGetDouble(chartId, CHART_PRICE_MAX, 0);
   if(height <= 0 || pmax <= pmin)
      return price;
   double scale = (pmax - pmin) / (double)height;
   return price + (bull ? -7.0 : 7.0) * scale;
}

int RsiBaseObjectCount() { return 3; }
int RsiWindowObjectCount() { return 5; }

#endif // ABF_RSI_DIVERGENCE_MQH
