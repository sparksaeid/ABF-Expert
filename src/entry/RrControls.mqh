// ABF Expert - live R:R label, lock and quick-RR controls (FR-018, FR-019).
#ifndef ABF_RR_CONTROLS_MQH
#define ABF_RR_CONTROLS_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"
#include "LineSetup.mqh"

struct RrControlsState
{
   bool locked;
   double lockedRr;
};

void RrControlsReset(RrControlsState &state)
{
   state.locked = false;
   state.lockedRr = 0.0;
}

double RrControlsLive(const EntrySetup &setup, const double livePrice)
{
   return RrRatio(setup.isBuy, livePrice, setup.sl, setup.tp);
}

void RrControlsQuickRr(EntrySetup &setup, const double livePrice, const double n, RrControlsState &state)
{
   setup.tp = RrTakeProfit(setup.isBuy, livePrice, setup.sl, n);
   if(state.locked)
      state.lockedRr = n;
}

void RrControlsToggleLock(RrControlsState &state, const EntrySetup &setup, const double livePrice)
{
   if(!state.locked)
   {
      state.locked = true;
      state.lockedRr = RrRatio(setup.isBuy, livePrice, setup.sl, setup.tp);
   }
   else
   {
      state.locked = false;
      state.lockedRr = 0.0;
   }
}

// A new setup armed while locked keeps the locked R:R (TP recomputed for the new setup).
void RrControlsApplyLockedToNewSetup(EntrySetup &setup, const double livePrice, RrControlsState &state)
{
   if(state.locked)
      setup.tp = RrTakeProfit(setup.isBuy, livePrice, setup.sl, state.lockedRr);
}

bool RrControlsShowOpenTradeRrLabel(const bool inpShowLiveRr)
{
   return inpShowLiveRr;
}

string RrControlsOpenTradeRrLabelName(const ulong ticket)
{
   return "PP_RTXT_RR_" + IntegerToString((long)ticket);
}

#endif // ABF_RR_CONTROLS_MQH
