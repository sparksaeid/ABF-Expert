// ABF Expert - SCALP DRAG gesture, spread-cost TP and resting pending line edits (FR-020, FR-021).
#ifndef ABF_SCALP_DRAG_MQH
#define ABF_SCALP_DRAG_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"
#include "InputBoxes.mqh"
#include "OrderMeta.mqh"

bool ScalpDragAccepted(const int dyPx, const int minPx)
{
   return MathAbs(dyPx) >= minPx;
}

bool ScalpDragBlockedByRiskLocks(const bool profitLocked, const bool ddLocked)
{
   return profitLocked || ddLocked;
}

// FR-020: TP = entry +/- (R*|entry-SL| + (R+1)*spread_price); QR=0 falls back to InpQuickDefaultR.
double ScalpTpPrice(const bool isBuy, const double entry, const double sl, const double rr,
                    const double point, const double spreadPoints)
{
   double useRr = rr == 0.0 ? InpQuickDefaultR : rr;
   double spreadPrice = spreadPoints * point;
   double distance = useRr * MathAbs(entry - sl) + (useRr + 1.0) * spreadPrice;
   return isBuy ? entry + distance : entry - distance;
}

double ScalpActionRr(const string rawText)
{
   return InputRrActionValue(rawText);
}

bool ScalpArmShouldTurnOff(const bool orderPlaced)
{
   return orderPlaced;
}

// R-32/F-020: drag pixel delta is quantized to InpQuickSnapPx after InpQuickMinPx acceptance.
int ScalpSnapDyPx(const int dyPx, const int snapPx)
{
   if(snapPx <= 0 || dyPx == 0)
      return dyPx;
   int sign = dyPx < 0 ? -1 : 1;
   int units = (MathAbs(dyPx) + snapPx / 2) / snapPx;
   if(units < 1)
      units = 1;
   return sign * units * snapPx;
}

bool ScalpIsQuickComment(const string comment)
{
   return StringFind(comment, "ABF-Quick#") == 0;
}

string ScalpPendingEntryLineName(const ulong ticket)
{
   return "PP_QLINE_ENTRY_" + IntegerToString((long)ticket);
}

string ScalpPendingSlLineName(const ulong ticket)
{
   return "PP_QLINE_SL_" + IntegerToString((long)ticket);
}

ulong ScalpPendingTicketFromLineName(const string name)
{
   string prefixes[2] = {"PP_QLINE_ENTRY_", "PP_QLINE_SL_"};
   for(int i = 0; i < 2; i++)
   {
      int len = StringLen(prefixes[i]);
      if(StringFind(name, prefixes[i]) == 0)
         return (ulong)StringToInteger(StringSubstr(name, len));
   }
   return 0;
}

void RestingEntryLineDrag(const double oldEntry, const double oldSl, const double oldTp,
                          const double deltaPrice, double &newEntry, double &newSl, double &newTp)
{
   newEntry = oldEntry + deltaPrice;
   newSl = oldSl + deltaPrice;
   newTp = oldTp + deltaPrice;
}

void RestingSlLineDrag(const double oldEntry, const double oldTp, const double newSl,
                       double &entry, double &sl, double &tp)
{
   entry = oldEntry;
   sl = newSl;
   tp = oldTp;
}

// Preserves the ABF-Quick#<suffix> comment through pending modify requests.
string RestingPendingComment(const string existingComment)
{
   return existingComment;
}

#endif // ABF_SCALP_DRAG_MQH
