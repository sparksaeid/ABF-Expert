// ABF Expert - P.BUY/P.SELL/MARKET setup prices, lines and live R:R (FR-012/013/014).
#ifndef ABF_LINE_SETUP_MQH
#define ABF_LINE_SETUP_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"

enum ENUM_ABF_ENTRY_MODE
{
   ABF_ENTRY_NONE = 0,
   ABF_ENTRY_PBUY = 1,
   ABF_ENTRY_PSELL = 2,
   ABF_ENTRY_MARKET = 3
};

struct EntrySetup
{
   bool active;
   bool isBuy;
   int mode;
   bool hasEntryLine;
   double entry;
   double refEntry;
   double sl;
   double tp;
};

void LineSetupClear(EntrySetup &setup)
{
   setup.active = false;
   setup.isBuy = true;
   setup.mode = ABF_ENTRY_NONE;
   setup.hasEntryLine = false;
   setup.entry = 0.0;
   setup.refEntry = 0.0;
   setup.sl = 0.0;
   setup.tp = 0.0;
}

void LineSetupPending(const bool isBuy, const double livePrice, const double slPoints,
                      const double tpPoints, const double point, const double pendingOffsetPoints,
                      EntrySetup &setup)
{
   double slDist = slPoints * point;
   double tpDist = tpPoints * point;
   double offset = pendingOffsetPoints * point;
   setup.active = true;
   setup.isBuy = isBuy;
   setup.mode = isBuy ? ABF_ENTRY_PBUY : ABF_ENTRY_PSELL;
   setup.hasEntryLine = true;
   if(isBuy)
   {
      // P.BUY is a pending BUY STOP: entry above live ask, SL below entry, TP above entry.
      setup.entry = livePrice + slDist + offset;
      setup.sl = setup.entry - slDist;
      setup.tp = setup.entry + tpDist;
   }
   else
   {
      // P.SELL is a pending SELL STOP: entry below live bid, SL above entry, TP below entry.
      setup.entry = livePrice - slDist - offset;
      setup.sl = setup.entry + slDist;
      setup.tp = setup.entry - tpDist;
   }
   setup.refEntry = setup.entry;
}

// FR-012/C138: clicking the active mode again removes the whole setup.
bool LineSetupTogglePending(const bool isBuy, const double livePrice, const double slPoints,
                            const double tpPoints, const double point, const double pendingOffsetPoints,
                            EntrySetup &setup)
{
   int target = isBuy ? ABF_ENTRY_PBUY : ABF_ENTRY_PSELL;
   if(setup.active && setup.mode == target)
   {
      LineSetupClear(setup);
      return false;
   }
   LineSetupPending(isBuy, livePrice, slPoints, tpPoints, point, pendingOffsetPoints, setup);
   return true;
}

void LineSetupMarket(const bool isBuy, const double livePrice, const double slPoints,
                     const double tpPoints, const double point, EntrySetup &setup)
{
   double slDist = slPoints * point;
   double tpDist = tpPoints * point;
   setup.active = true;
   setup.isBuy = isBuy;
   setup.mode = ABF_ENTRY_MARKET;
   setup.hasEntryLine = false;
   setup.entry = 0.0;
   setup.refEntry = livePrice;
   if(isBuy)
   {
      setup.sl = livePrice - slDist;
      setup.tp = livePrice + tpDist;
   }
   else
   {
      setup.sl = livePrice + slDist;
      setup.tp = livePrice - tpDist;
   }
}

void LineSetupMoveSL(EntrySetup &setup, const double newSl)
{
   setup.sl = newSl;
}

void LineSetupMoveTP(EntrySetup &setup, const double newTp)
{
   setup.tp = newTp;
}

double LineSetupLiveRr(EntrySetup &setup, const double livePrice)
{
   return RrRatio(setup.isBuy, livePrice, setup.sl, setup.tp);
}

// InpRRBasis=0 uses fixed geometric |TP-entry|/|entry-SL|; default/live uses live market price.
double LineSetupRrBasisValue(EntrySetup &setup, const double livePrice)
{
   if(InpRRBasis == 0)
   {
      double ref = setup.hasEntryLine ? setup.entry : setup.refEntry;
      if(ref <= 0.0)
         ref = livePrice;
      double risk = MathAbs(ref - setup.sl);
      if(risk <= 0.0)
         return 0.0;
      return MathAbs(setup.tp - ref) / risk;
   }
   return LineSetupLiveRr(setup, livePrice);
}

string LineSetupRrLabel(EntrySetup &setup, const double livePrice)
{
   return StringFormat("R:R %.2f", LineSetupRrBasisValue(setup, livePrice));
}

#endif // ABF_LINE_SETUP_MQH
