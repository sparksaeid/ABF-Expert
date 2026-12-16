// ABF Expert - CLOSE PROFIT / CLOSE LOSS selective closes (FR-023).
#ifndef ABF_SELECTIVE_CLOSE_MQH
#define ABF_SELECTIVE_CLOSE_MQH

#include "../core/Log.mqh"
#include "../entry/OrderGateway.mqh"

bool SelectiveCloseMatches(const bool closeProfit, const double positionProfit)
{
   if(closeProfit)
      return positionProfit > 0.0;
   return positionProfit < 0.0;
}

int SelectiveCloseApply(const string symbol, const long magic, const bool closeProfit)
{
   int closed = 0;
   int ownedBefore = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != symbol || (long)PositionGetInteger(POSITION_MAGIC) != magic)
         continue;
      ownedBefore++;
      if(!SelectiveCloseMatches(closeProfit, PositionGetDouble(POSITION_PROFIT)))
         continue;
      int retcode = 0;
      if(OrderGatewayCloseFull(ticket, retcode))
         closed++;
   }
   int left = ownedBefore - closed;
   Print(closeProfit ? LogClosedProfit(closed, left) : LogClosedLoss(closed, left));
   return closed;
}

#endif // ABF_SELECTIVE_CLOSE_MQH
