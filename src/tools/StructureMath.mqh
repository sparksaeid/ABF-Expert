// ABF Expert - BOS/CHoCH structure math (FR-045, R-20).
#ifndef ABF_STRUCTURE_MATH_MQH
#define ABF_STRUCTURE_MATH_MQH

#include "ToolBase.mqh"

int StructureFindBreakBar(ToolBar &bars[], const int pivotIndex, const bool pivotHigh)
{
   if(pivotIndex < 0 || pivotIndex >= ArraySize(bars))
      return -1;
   double level = pivotHigh ? bars[pivotIndex].high : bars[pivotIndex].low;
   for(int i = pivotIndex + 1; i < ArraySize(bars); i++)
   {
      if(pivotHigh && bars[i].close > level)
         return i;
      if(!pivotHigh && bars[i].close < level)
         return i;
   }
   return -1;
}

// BOS continues running trend; CHoCH flips it; break direction becomes the new trend.
string StructureClassify(const bool trendBull, const bool breakBullish, bool &newTrendBull)
{
   newTrendBull = breakBullish;
   if(breakBullish == trendBull)
      return "BOS";
   return "CHoCH";
}

string StructureLineName(const int index) { return "ABFSTR_L_" + IntegerToString(index); }
string StructureTextName(const int index) { return "ABFSTR_T_" + IntegerToString(index); }

int StructureStyle(const string kind) { return kind == "BOS" ? 1 : 0; }
int StructureWidth(const string kind) { return kind == "BOS" ? 1 : 2; }
long StructureColor(const string kind) { return kind == "BOS" ? 4536050 : 8493320; }

#endif // ABF_STRUCTURE_MATH_MQH
