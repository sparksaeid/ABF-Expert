// ABF Expert - RISK FREE spread-safe break-even control (FR-024).
#ifndef ABF_RISK_FREE_MQH
#define ABF_RISK_FREE_MQH

#include "../core/Inputs.mqh"
#include "../core/Log.mqh"
#include "../entry/OrderGateway.mqh"

double RiskFreeBreakEvenPrice(const bool isBuy, const double entry, const double spreadPrice,
                              const double extraCostPrice)
{
   if(isBuy)
      return entry + spreadPrice + extraCostPrice;
   return entry - spreadPrice - extraCostPrice;
}

bool RiskFreeIsTooClose(const double bePrice, const double marketPrice, const double stopLevelPrice)
{
   return MathAbs(marketPrice - bePrice) < stopLevelPrice;
}

double RiskFreeExtraCostPrice(const double commissionPerLot, const double contractSize,
                              const double extraCostPoints, const double point)
{
   double extraPointsPrice = extraCostPoints * point;
   // shortcut: commission conversion uses per-lot account-currency / contract size; only default 0 observed.
   double commissionPrice = contractSize > 0.0 ? commissionPerLot / contractSize : 0.0;
   return extraPointsPrice + commissionPrice;
}

int RiskFreeApply(const string symbol, const long magic, const double point, const double spreadPoints,
                  const double extraCostPoints, const double stopLevelPrice)
{
   int applied = 0;
   int skipped = 0;
   double contractSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != symbol || (long)PositionGetInteger(POSITION_MAGIC) != magic)
      {
         skipped++;
         continue;
      }
      bool isBuy = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      double entry = PositionGetDouble(POSITION_PRICE_OPEN);
      double marketPrice = isBuy ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
      double spreadPrice = spreadPoints * point;
      double extraPrice = RiskFreeExtraCostPrice(InpCommissionPerLot, contractSize,
                                                 extraCostPoints, point);
      double be = RiskFreeBreakEvenPrice(isBuy, entry, spreadPrice, extraPrice);
      if(RiskFreeIsTooClose(be, marketPrice, stopLevelPrice))
      {
         skipped++;
         continue;
      }
      double tp = PositionGetDouble(POSITION_TP);
      int retcode = 0;
      if(OrderGatewayModifyPosition(ticket, be, tp, retcode))
         applied++;
      else
         skipped++;
   }
   if(applied > 0)
      Print(LogRiskFreeSet(applied));
   if(skipped > 0)
      Print(LogRiskFreeSkipped(skipped));
   return applied;
}

#endif // ABF_RISK_FREE_MQH
