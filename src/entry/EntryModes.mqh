// ABF Expert - entry mode and DIR state (FR-014).
#ifndef ABF_ENTRY_MODES_MQH
#define ABF_ENTRY_MODES_MQH

#include "LineSetup.mqh"

void EntryDirToggle(bool &buyDir)
{
   buyDir = !buyDir;
}

string EntryDirText(const bool buyDir)
{
   return buyDir ? "BUY" : "SELL";
}

bool EntryMarketToggle(const bool &buyDir, const double livePrice, const double slPoints,
                       const double tpPoints, const double point, EntrySetup &setup)
{
   if(setup.active && setup.mode == ABF_ENTRY_MARKET)
   {
      LineSetupClear(setup);
      return false;
   }
   LineSetupMarket(buyDir, livePrice, slPoints, tpPoints, point, setup);
   return true;
}

#endif // ABF_ENTRY_MODES_MQH
