// ABF Expert - Order Block zone geometry, states and member invariants (FR-046, R-29/R-35).
#ifndef ABF_ORDER_BLOCK_MQH
#define ABF_ORDER_BLOCK_MQH

#include "ToolBase.mqh"

struct ObZone
{
   bool isBuy;
   double top;
   double bottom;
   datetime time1;
   datetime time2;
   int touches;
   string grade;
   string state;
};

string ObZoneName(const int i) { return "FM_OB_MT5_" + IntegerToString(i) + "_ZONE"; }
string ObMidName(const int i) { return "FM_OB_MT5_" + IntegerToString(i) + "_MID"; }
string ObTextName(const int i) { return "FM_OB_MT5_" + IntegerToString(i) + "_TEXT"; }

double ObMidPrice(const double top, const double bottom)
{
   return (top + bottom) / 2.0;
}

// R-29/R-35 member invariants: strict w=5 BOS candidate extreme over [pivot..first break],
// anchor strict >=6-bar fractal, pivot->break gap >=11, anchor->break <=24.
bool ObMemberInvariants(const int pivotIdx, const int anchorIdx, const int breakIdx, const bool anchorIsFractal)
{
   if(!anchorIsFractal)
      return false;
   if(breakIdx - pivotIdx < 11)
      return false;
   if(breakIdx - anchorIdx > 24)
      return false;
   if(anchorIdx < pivotIdx || anchorIdx > breakIdx)
      return false;
   return true;
}

string ObStateText(const int touches, const bool broken)
{
   if(broken)
      return "BROKEN";
   if(touches <= 0)
      return "FRESH";
   return "TOUCHED x" + IntegerToString(touches);
}

string ObTextPattern(const string side, const string grade, const int score, const string state)
{
   return side + " | " + grade + " | " + IntegerToString(score) + " | " + state;
}

// Combined zone: union bounds, earliest time1, additive member touch sum, appended last.
void ObCombineZone(const ObZone &a, const ObZone &b, ObZone &out)
{
   out.isBuy = a.isBuy;
   out.top = MathMax(a.top, b.top);
   out.bottom = MathMin(a.bottom, b.bottom);
   out.time1 = a.time1 < b.time1 ? a.time1 : b.time1;
   out.time2 = a.time2 > b.time2 ? a.time2 : b.time2;
   out.touches = a.touches + b.touches;
   out.grade = a.grade;
   out.state = a.state;
}

#endif // ABF_ORDER_BLOCK_MQH
