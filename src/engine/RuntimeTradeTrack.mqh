// ABF Expert - open-position tracking: initial SL for live R:R and SL closest-move lock (FR-019, R-31).
#ifndef ABF_RUNTIME_TRADE_TRACK_MQH
#define ABF_RUNTIME_TRADE_TRACK_MQH

#include "RuntimeState.mqh"
#include "../core/Inputs.mqh"
#include "../entry/OrderGateway.mqh"
#include "../entry/TradeLabels.mqh"

ulong g_rtTrTicket[];
double g_rtTrInitialSl[];
double g_rtTrLastSl[];

void RtTradeTrackReset()
{
   ArrayResize(g_rtTrTicket, 0);
   ArrayResize(g_rtTrInitialSl, 0);
   ArrayResize(g_rtTrLastSl, 0);
}

int RtTradeTrackEnsure(const ulong ticket, const double currentSl)
{
   for(int i = 0; i < ArraySize(g_rtTrTicket); i++)
      if(g_rtTrTicket[i] == ticket)
      {
         if(g_rtTrInitialSl[i] <= 0.0 && currentSl > 0.0)
            g_rtTrInitialSl[i] = currentSl;
         if(g_rtTrLastSl[i] <= 0.0 && currentSl > 0.0)
            g_rtTrLastSl[i] = currentSl;
         return i;
      }
   int n = ArraySize(g_rtTrTicket);
   ArrayResize(g_rtTrTicket, n + 1);
   ArrayResize(g_rtTrInitialSl, n + 1);
   ArrayResize(g_rtTrLastSl, n + 1);
   g_rtTrTicket[n] = ticket;
   g_rtTrInitialSl[n] = currentSl;
   g_rtTrLastSl[n] = currentSl;
   return n;
}

double RtTradeTrackInitialSl(const ulong ticket)
{
   for(int i = 0; i < ArraySize(g_rtTrTicket); i++)
      if(g_rtTrTicket[i] == ticket)
         return g_rtTrInitialSl[i];
   return 0.0;
}

void RtTradeTrackPrune()
{
   int keep = 0;
   for(int i = 0; i < ArraySize(g_rtTrTicket); i++)
   {
      bool found = false;
      for(int p = PositionsTotal() - 1; p >= 0; p--)
         if(PositionGetTicket(p) == g_rtTrTicket[i])
         {
            found = true;
            break;
         }
      if(!found)
         continue;
      if(keep != i)
      {
         g_rtTrTicket[keep] = g_rtTrTicket[i];
         g_rtTrInitialSl[keep] = g_rtTrInitialSl[i];
         g_rtTrLastSl[keep] = g_rtTrLastSl[i];
      }
      keep++;
   }
   ArrayResize(g_rtTrTicket, keep);
   ArrayResize(g_rtTrInitialSl, keep);
   ArrayResize(g_rtTrLastSl, keep);
}

// R-31: when InpLockSLAfterEntry=true a farther stop move is rejected/restored; closer moves pass.
void RtTradeTrackSync()
{
   double point = RtPoint();
   double eps = point > 0.0 ? point / 10.0 : 1e-9;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
         (long)PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      bool isBuy = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      double currentSl = PositionGetDouble(POSITION_SL);
      int idx = RtTradeTrackEnsure(ticket, currentSl);
      if(currentSl <= 0.0)
         continue;
      double oldSl = g_rtTrLastSl[idx];
      if(oldSl <= 0.0)
      {
         g_rtTrLastSl[idx] = currentSl;
         continue;
      }
      if(MathAbs(currentSl - oldSl) <= eps)
         continue;
      if(!TradeSlMoveAllowed(InpLockSLAfterEntry, isBuy, oldSl, currentSl))
      {
         double tp = PositionGetDouble(POSITION_TP);
         int retcode = 0;
         if(OrderGatewayModifyPosition(ticket, oldSl, tp, retcode))
         {
            g_rtTrLastSl[idx] = oldSl;
            continue;
         }
         continue;
      }
      g_rtTrLastSl[idx] = currentSl;
   }
   RtTradeTrackPrune();
}

#endif // ABF_RUNTIME_TRADE_TRACK_MQH
