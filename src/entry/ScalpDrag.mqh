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
