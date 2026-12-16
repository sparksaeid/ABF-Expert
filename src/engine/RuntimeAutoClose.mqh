// ABF Expert - runtime AUTO CLOSE R-level evaluation (FR-027, FR-028).
// Uses captured R-level formulas; only own-magic positions are touched (SEC-004).
#ifndef ABF_RUNTIME_AUTOCLOSE_MQH
#define ABF_RUNTIME_AUTOCLOSE_MQH

#include "RuntimeState.mqh"
#include "../exit/AutoClose.mqh"

ulong g_rtAcTickets[];
double g_rtAcInitialSl[];
int g_rtAcLevels[];

void RtAutoCloseReset()
{
   ArrayResize(g_rtAcTickets, 0);
   ArrayResize(g_rtAcInitialSl, 0);
   ArrayResize(g_rtAcLevels, 0);
}

int RtAutoCloseTrack(const ulong ticket, const double initialSl)
{
   for(int i = 0; i < ArraySize(g_rtAcTickets); i++)
      if(g_rtAcTickets[i] == ticket)
         return i;
   int n = ArraySize(g_rtAcTickets);
   ArrayResize(g_rtAcTickets, n + 1);
   ArrayResize(g_rtAcInitialSl, n + 1);
   ArrayResize(g_rtAcLevels, n + 1);
   g_rtAcTickets[n] = ticket;
   g_rtAcInitialSl[n] = initialSl;
   g_rtAcLevels[n] = 0;
   return n;
}

void RtAutoClosePrune()
{
   int keep = 0;
   for(int i = 0; i < ArraySize(g_rtAcTickets); i++)
   {
      bool found = false;
      for(int p = PositionsTotal() - 1; p >= 0; p--)
      {
         if(PositionGetTicket(p) == g_rtAcTickets[i])
         {
            found = true;
            break;
         }
      }
      if(!found)
         continue;
      if(keep != i)
      {
         g_rtAcTickets[keep] = g_rtAcTickets[i];
         g_rtAcInitialSl[keep] = g_rtAcInitialSl[i];
         g_rtAcLevels[keep] = g_rtAcLevels[i];
      }
      keep++;
   }
   ArrayResize(g_rtAcTickets, keep);
   ArrayResize(g_rtAcInitialSl, keep);
   ArrayResize(g_rtAcLevels, keep);
}

void RtAutoCloseTick()
{
   double point = RtPoint();
   double pct = RtBoxPoints("PPUI_EDIT_APARTIAL", InpAutoPartialPct);
   double step = RtVolumeStep();
   double minLot = RtMinLot();
   double spreadPrice = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * point;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
         (long)PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      double currentSl = PositionGetDouble(POSITION_SL);
      if(currentSl <= 0.0)
         continue;
      int idx = RtAutoCloseTrack(ticket, currentSl);
      bool isBuy = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      double entry = PositionGetDouble(POSITION_PRICE_OPEN);
      double initialSl = g_rtAcInitialSl[idx];
      double risk = MathAbs(entry - initialSl);
      if(risk <= 0.0)
         continue;
      double be = AutoCloseBreakEven(isBuy, entry, spreadPrice);
      double marketPrice = isBuy ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      int level = g_rtAcLevels[idx];
      while(level < 5)
      {
         int nextLevel = level + 1;
         double trigger = isBuy ? entry + nextLevel * risk : entry - nextLevel * risk;
         bool reached = isBuy ? marketPrice >= trigger : marketPrice <= trigger;
         if(!reached)
            break;
         double volume = PositionGetDouble(POSITION_VOLUME);
         double closeVol = AutoCloseLevelVolume(volume, pct, step);
         if(closeVol >= minLot && closeVol > 0.0)
         {
            int retcode = 0;
            if(OrderGatewayClosePartial(ticket, closeVol, retcode))
               Print(AutoClosePartialLog(pct, closeVol, ticket));
         }
         double targetSl = AutoCloseStopForTrigger(isBuy, be, initialSl, nextLevel);
         double tp = PositionGetDouble(POSITION_TP);
         bool favorable = TrailingIsFavorable(isBuy, currentSl, targetSl);
         if(favorable)
         {
            int retcode = 0;
            if(OrderGatewayModifyPosition(ticket, targetSl, tp, retcode))
            {
               Print(AutoCloseStopLog(ticket, targetSl, nextLevel));
               currentSl = targetSl;
            }
         }
         level = nextLevel;
         g_rtAcLevels[idx] = level;
      }
   }
   RtAutoClosePrune();
}

#endif // ABF_RUNTIME_AUTOCLOSE_MQH
