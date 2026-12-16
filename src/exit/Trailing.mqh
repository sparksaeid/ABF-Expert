// ABF Expert - TRAIL STOP and PROFIT TRAIL controls (FR-025, FR-026).
#ifndef ABF_TRAILING_MQH
#define ABF_TRAILING_MQH

#include "../core/Log.mqh"
#include "../entry/OrderGateway.mqh"

double TrailingDesiredSl(const bool isBuy, const double marketPrice, const double trailPoints, const double point)
{
   return isBuy ? marketPrice - trailPoints * point : marketPrice + trailPoints * point;
}

bool TrailingIsFavorable(const bool isBuy, const double currentSl, const double newSl)
{
   return isBuy ? newSl > currentSl : newSl < currentSl;
}

// R-33: TRAIL ON trails immediately; PROFIT TRAIL alone gates until box reached; both ON = immediate.
bool TrailingShouldUpdate(const bool trailOn, const bool ptrailOn, const bool isBuy,
                          const double floatingProfitPoints, const double ptrailBoxPoints,
                          const double currentSl, const double newSl)
{
   if(!trailOn && !ptrailOn)
      return false;
   if(!trailOn && ptrailOn && floatingProfitPoints < ptrailBoxPoints)
      return false;
   return TrailingIsFavorable(isBuy, currentSl, newSl);
}

string TrailingCloseResetLog()
{
   return LogTradeClosedTrailReset();
}

void TrailingApply(const string symbol, const long magic, const double point, const double trailPoints,
                   const double ptrailBoxPoints, const bool trailOn, const bool ptrailOn)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != symbol || (long)PositionGetInteger(POSITION_MAGIC) != magic)
         continue;
      bool isBuy = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      double entry = PositionGetDouble(POSITION_PRICE_OPEN);
      double marketPrice = isBuy ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
      double profitPoints = (isBuy ? marketPrice - entry : entry - marketPrice) / point;
      double currentSl = PositionGetDouble(POSITION_SL);
      double newSl = TrailingDesiredSl(isBuy, marketPrice, trailPoints, point);
      if(!TrailingShouldUpdate(trailOn, ptrailOn, isBuy, profitPoints, ptrailBoxPoints, currentSl, newSl))
         continue;
      double tp = PositionGetDouble(POSITION_TP);
      int retcode = 0;
      OrderGatewayModifyPosition(ticket, newSl, tp, retcode);
   }
}

#endif // ABF_TRAILING_MQH
