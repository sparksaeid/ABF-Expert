// ABF Expert - Supply/Demand tool object names, 8 slots and labels (FR-047, R-30).
#ifndef ABF_SUPPLY_DEMAND_MQH
#define ABF_SUPPLY_DEMAND_MQH

#include "SupplyDemandMath.mqh"

string SdZoneName(const int i) { return "ABFZ_O_" + IntegerToString(i); }
string SdRectName(const int i) { return "ABFZ_R_" + IntegerToString(i); }
string SdLabelName(const int i) { return "ABFZ_T_" + IntegerToString(i); }

string SdSlotTf(const int slot)
{
   switch(slot)
   {
      case 0: return "M1";
      case 1: return "M5";
      case 2: return "M15";
      case 3: return "M30";
      case 4: return "H1";
      case 5: return "H4";
      case 6: return "D1";
      case 7: return "W1";
   }
   return "";
}

string SdLabelPattern(const string tfLabel, const bool demand, const string grade, const int touches)
{
   return tfLabel + (demand ? "  DEMAND  " : "  SUPPLY  ") + grade + "  x" + IntegerToString(touches);
}

string SdTooltip(const string tfLabel, const bool demand, const string grade, const int touches)
{
   string state = touches == 0 ? "fresh" : "touched " + IntegerToString(touches) + "x";
   return tfLabel + (demand ? " DEMAND - mother candle zone - grade " : " SUPPLY - mother candle zone - grade ") +
          grade + " (" + state + ")";
}

int SdSlotCount()
{
   return 8;
}

// Live capture004/005 boundary bracket: selected zone age max 2453; excluded >=2490/valid.
int SdLookbackBars()
{
   return 2475;
}

// Live R11/R12 boundary bracket: excluded M1 candidate mother age 16, selected minimum
// M1 age 21; but reference keeps a D1 zone aged 7 bars (R12B), so the empirical minimum
// mother age 20 applies to the M1 slot only (bounded).
int SdMinAgeBars()
{
   return 20;
}

#endif // ABF_SUPPLY_DEMAND_MQH
