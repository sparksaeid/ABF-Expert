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

double RtRsiLabelPrice(const long chartId, const datetime t, const double price, const bool bull)
{
   int x = 0, y = 0, sub = 0;
   datetime outT = t;
   double outP = price;
   if(!ChartTimePriceToXY(chartId, 0, t, price, x, y) ||
      !ChartXYToTimePrice(chartId, x, y + (bull ? 12 : -12), sub, outT, outP))
      return price;
   return outP;
}

int RsiBaseObjectCount() { return 3; }
int RsiWindowObjectCount() { return 5; }

#endif // ABF_RSI_DIVERGENCE_MQH
