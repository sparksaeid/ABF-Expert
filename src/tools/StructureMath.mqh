// ABF Expert - BOS/CHoCH structure math (FR-045, R-20).
#ifndef ABF_STRUCTURE_MATH_MQH
#define ABF_STRUCTURE_MATH_MQH

#include "ToolBase.mqh"

struct StructureSwing
{
   bool valid;
   bool isHigh;
   int index;
   double price;
};

struct StructureEvent
{
   int pivotIndex;
   int breakIndex;
   bool pivotHigh;
   bool bos;
   double price;
};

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

void StructurePushSwing(StructureSwing &items[], const bool isHigh, const int index, const double price)
{
   int n = ArraySize(items);
   ArrayResize(items, n + 1);
   items[n].valid = true;
   items[n].isHigh = isHigh;
   items[n].index = index;
   items[n].price = price;
}

bool StructureBestHigh(StructureSwing &items[], StructureSwing &out)
{
   int n = ArraySize(items);
   if(n <= 0)
      return false;
   out = items[0];
   for(int i = 1; i < n; i++)
   {
      if(items[i].price > out.price)
         out = items[i];
   }
   return true;
}

bool StructureBestLow(StructureSwing &items[], StructureSwing &out)
{
   int n = ArraySize(items);
   if(n <= 0)
      return false;
   out = items[0];
   for(int i = 1; i < n; i++)
   {
      if(items[i].price < out.price)
         out = items[i];
   }
   return true;
}

bool StructureStrictHighAt(ToolBar &bars[], const int index, const int leftWing, const int rightWing, const int lastClosed)
{
   if(index - leftWing < 0 || index + rightWing > lastClosed)
      return false;
   for(int k = 1; k <= leftWing; k++)
      if(bars[index].high <= bars[index - k].high)
         return false;
   for(int k = 1; k <= rightWing; k++)
      if(bars[index].high <= bars[index + k].high)
         return false;
   return true;
}

bool StructureStrictLowAt(ToolBar &bars[], const int index, const int leftWing, const int rightWing, const int lastClosed)
{
   if(index - leftWing < 0 || index + rightWing > lastClosed)
      return false;
   for(int k = 1; k <= leftWing; k++)
      if(bars[index].low >= bars[index - k].low)
         return false;
   for(int k = 1; k <= rightWing; k++)
      if(bars[index].low >= bars[index + k].low)
         return false;
   return true;
}

// Stateful protected-swing event detector (capture004/005/R6 evidence):
// strict left2/right5 pivots; BOS uses highest/lowest pending swing since last event;
// CHoCH uses the protected opposite extreme of the previous event leg (raw range
// from selected pivot through break bar); the first event in a fresh window is BOS.
int StructureDetectEvents(ToolBar &bars[], const int lastClosed, const int processBars,
                          const int leftWing, const int rightWing, StructureEvent &events[])
{
   ArrayResize(events, 0);
   int start = lastClosed - processBars + 1;
   if(start < 0)
      start = 0;
   StructureSwing pendingHigh[];
   StructureSwing pendingLow[];
   ArrayResize(pendingHigh, 0);
   ArrayResize(pendingLow, 0);
   StructureSwing protectedHigh;
   StructureSwing protectedLow;
   protectedHigh.valid = false;
   protectedHigh.isHigh = true;
   protectedHigh.index = -1;
   protectedHigh.price = 0.0;
   protectedLow.valid = false;
   protectedLow.isHigh = false;
   protectedLow.index = -1;
   protectedLow.price = 0.0;
   int trend = -1; // -1 fresh, 0 bearish, 1 bullish
   for(int k = start; k <= lastClosed; k++)
   {
      int pivot = k - rightWing;
      if(pivot >= start + leftWing && pivot <= lastClosed - rightWing)
      {
         if(StructureStrictHighAt(bars, pivot, leftWing, rightWing, lastClosed))
            StructurePushSwing(pendingHigh, true, pivot, bars[pivot].high);
         if(StructureStrictLowAt(bars, pivot, leftWing, rightWing, lastClosed))
            StructurePushSwing(pendingLow, false, pivot, bars[pivot].low);
      }
      StructureSwing activeHigh;
      StructureSwing activeLow;
      activeHigh.valid = false;
      activeHigh.isHigh = true;
      activeHigh.index = -1;
      activeHigh.price = 0.0;
      activeLow.valid = false;
      activeLow.isHigh = false;
      activeLow.index = -1;
      activeLow.price = 0.0;
      bool hasHigh = false;
      bool hasLow = false;
      if(trend == 1)
      {
         hasHigh = StructureBestHigh(pendingHigh, activeHigh);
         if(protectedLow.valid)
         {
            activeLow = protectedLow;
            hasLow = true;
         }
      }
      else if(trend == 0)
      {
         if(protectedHigh.valid)
         {
            activeHigh = protectedHigh;
            hasHigh = true;
         }
         hasLow = StructureBestLow(pendingLow, activeLow);
      }
      else
      {
         hasHigh = StructureBestHigh(pendingHigh, activeHigh);
         hasLow = StructureBestLow(pendingLow, activeLow);
      }
      bool breakHigh = false;
      bool breakLow = false;
      if(hasHigh && bars[k].close > activeHigh.price)
         breakHigh = true;
      else if(hasLow && bars[k].close < activeLow.price)
         breakLow = true;
      if(!breakHigh && !breakLow)
         continue;
      StructureSwing selected = breakHigh ? activeHigh : activeLow;
      bool bos = trend == -1 || ((trend == 1) == breakHigh);
      int evCount = ArraySize(events);
      ArrayResize(events, evCount + 1);
      events[evCount].pivotIndex = selected.index;
      events[evCount].breakIndex = k;
      events[evCount].pivotHigh = breakHigh;
      events[evCount].bos = bos;
      events[evCount].price = selected.price;
      trend = breakHigh ? 1 : 0;
      if(breakHigh)
      {
         int mn = selected.index;
         for(int j = selected.index + 1; j <= k; j++)
            if(bars[j].low < bars[mn].low)
               mn = j;
         protectedLow.valid = true;
         protectedLow.isHigh = false;
         protectedLow.index = mn;
         protectedLow.price = bars[mn].low;
         protectedHigh.valid = false;
      }
      else
      {
         int mx = selected.index;
         for(int j = selected.index + 1; j <= k; j++)
            if(bars[j].high > bars[mx].high)
               mx = j;
         protectedHigh.valid = true;
         protectedHigh.isHigh = true;
         protectedHigh.index = mx;
         protectedHigh.price = bars[mx].high;
         protectedLow.valid = false;
      }
      ArrayResize(pendingHigh, 0);
      ArrayResize(pendingLow, 0);
   }
   return ArraySize(events);
}

#endif // ABF_STRUCTURE_MATH_MQH
