// ABF Expert - trendlines tool contracts: pivots, age, names and optional row labels (FR-039).
#ifndef ABF_TRENDLINES_MQH
#define ABF_TRENDLINES_MQH

#include "TrendlineFit.mqh"
#include "ToolNaming.mqh"
#include "../core/Inputs.mqh"

const int TOOL_TL_PIVOT_WING = 3;
const int TOOL_TL_MAX_ANCHOR_AGE = 140;
const int TOOL_TL_TOUCH_WINDOW = 220;
const int TOOL_TL_MIN_TOUCHES = 2;

string ToolTrendlinesRowLabel(const bool resistance, const string tfLabel, const int touches)
{
   return tfLabel + (resistance ? " res  x" : " sup  x") + IntegerToString(touches);
}

bool ToolTrendlinesShowTouches()
{
   return InpTLShowTouches;
}

bool ToolTrendlineAgeValid(const int lastClosedIndex, const int anchorIndex)
{
   return (lastClosedIndex - anchorIndex) < TOOL_TL_MAX_ANCHOR_AGE;
}

#endif // ABF_TRENDLINES_MQH
