// ABF Expert - centralized order gateway: only place in src/ allowed to call trade APIs (SEC-004).
#ifndef ABF_ORDER_GATEWAY_MQH
#define ABF_ORDER_GATEWAY_MQH

#include "../core/Inputs.mqh"
#include "../core/Log.mqh"
#include "OrderMeta.mqh"
#include <Trade\Trade.mqh>

string OrderGatewayBrokerText(const int retcode)
{
   switch(retcode)
   {
      case 10016: return "invalid stops";
      case 10018: return "market closed";
      case 10031: return "no connection";
   }
   return "broker error " + IntegerToString(retcode);
}

string OrderGatewayFailureMessage(const int retcode, const int minPoints)
{
   return LogBrokerFailure(retcode, OrderGatewayBrokerText(retcode), minPoints);
}

bool OrderGatewayValidateRequest(const bool hasOrderType, const bool hasLines, string &message)
{
   if(!hasOrderType)
   {
      message = LogNoOrderTypeText();
      return false;
   }
   if(!hasLines)
   {
      message = LogMissingLinesText();
      return false;
   }
   return true;
}

// NFR-003: ambiguous validation emits Alert + journal and sends no order.
bool OrderGatewayEmitFailure(const string message)
{
   LogEmitAlertAndJournal(message);
   return false;
}

bool OrderGatewaySend(const bool isBuy, const bool market, const double lots, const double price,
                      const double sl, const double tp, const string symbol, const string comment,
                      const long magic, int &retcode, string &brokerText, ulong &ticket)
{
   MqlTradeRequest req;
   MqlTradeResult res;
   ZeroMemory(req);
   ZeroMemory(res);
   req.action = market ? TRADE_ACTION_DEAL : TRADE_ACTION_PENDING;
   req.symbol = symbol;
   req.volume = lots;
   if(market)
      req.type = isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   else
      req.type = isBuy ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
   req.price = price;
   req.sl = sl;
   req.tp = tp;
   req.magic = (ulong)magic;
   req.comment = comment;
   bool sent = OrderSend(req, res);
   retcode = (int)res.retcode;
   brokerText = OrderGatewayBrokerText(retcode);
   ticket = res.order;
   return sent && (res.retcode == TRADE_RETCODE_DONE || res.retcode == TRADE_RETCODE_PLACED);
}

// Pending scalp orders use a LIMIT when the pressed entry is on the passive side of the market, else STOP.
bool OrderGatewaySendScalp(const bool isBuy, const double lots, const double price, const double sl,
                           const double tp, const string symbol, const string comment, const long magic,
                           int &retcode, string &brokerText, ulong &ticket)
{
   MqlTradeRequest req;
   MqlTradeResult res;
   ZeroMemory(req);
   ZeroMemory(res);
   double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
   bool stopOrder = isBuy ? price > ask : price < bid;
   req.action = TRADE_ACTION_PENDING;
   req.symbol = symbol;
   req.volume = lots;
   if(isBuy)
      req.type = stopOrder ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_BUY_LIMIT;
   else
      req.type = stopOrder ? ORDER_TYPE_SELL_STOP : ORDER_TYPE_SELL_LIMIT;
   req.price = price;
   req.sl = sl;
   req.tp = tp;
   req.magic = (ulong)magic;
   req.comment = comment;
   bool sent = OrderSend(req, res);
   retcode = (int)res.retcode;
   brokerText = OrderGatewayBrokerText(retcode);
   ticket = res.order;
   return sent && (res.retcode == TRADE_RETCODE_DONE || res.retcode == TRADE_RETCODE_PLACED);
}

int OrderGatewayCloseAllOwned(const string symbol, const long magic)
{
   int closed = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != symbol || (long)PositionGetInteger(POSITION_MAGIC) != magic)
         continue;
      int retcode = 0;
      if(OrderGatewayCloseFull(ticket, retcode))
         closed++;
   }
   return closed;
}

bool OrderGatewayRiskLockAllows(const bool profitLocked, const bool ddLocked, const double profitLimitPct,
                                const double autoClosePct, string &message)
{
   if(profitLocked)
   {
      message = LogProfitLimitBlocked(profitLimitPct);
      return false;
   }
   if(ddLocked)
   {
      message = LogAutoCloseDdBlocked(autoClosePct);
      return false;
   }
   return true;
}

bool OrderGatewayClosePartial(const ulong ticket, const double volume, int &retcode)
{
   if(!PositionSelectByTicket(ticket))
      return false;
   long magic = PositionGetInteger(POSITION_MAGIC);
   CTrade trade;
   trade.SetExpertMagicNumber(magic);
   bool ok = trade.PositionClosePartial(ticket, volume);
   retcode = (int)trade.ResultRetcode();
   return ok;
}

bool OrderGatewayCloseFull(const ulong ticket, int &retcode)
{
   if(!PositionSelectByTicket(ticket))
      return false;
   long magic = PositionGetInteger(POSITION_MAGIC);
   CTrade trade;
   trade.SetExpertMagicNumber(magic);
   bool ok = trade.PositionClose(ticket);
   retcode = (int)trade.ResultRetcode();
   return ok;
}

bool OrderGatewayModifyPosition(const ulong ticket, const double sl, const double tp, int &retcode)
{
   if(!PositionSelectByTicket(ticket))
      return false;
   long magic = PositionGetInteger(POSITION_MAGIC);
   CTrade trade;
   trade.SetExpertMagicNumber(magic);
   bool ok = trade.PositionModify(ticket, sl, tp);
   retcode = (int)trade.ResultRetcode();
   return ok;
}

// Pending order modify for resting scalp lines; comment suffix is passed through unchanged.
bool OrderGatewayModifyPending(const ulong ticket, const double price, const double sl, const double tp,
                               const string comment, int &retcode)
{
   MqlTradeRequest req;
   MqlTradeResult res;
   ZeroMemory(req);
   ZeroMemory(res);
   req.action = TRADE_ACTION_MODIFY;
   req.order = ticket;
   req.price = price;
   req.sl = sl;
   req.tp = tp;
   req.comment = comment;
   bool sent = OrderSend(req, res);
   retcode = (int)res.retcode;
   return sent && (res.retcode == TRADE_RETCODE_DONE || res.retcode == TRADE_RETCODE_PLACED);
}

int OrderGatewayCancelAllPending(const string symbol, const long magic, ulong &cancelled[])
{
   ArrayResize(cancelled, 0);
   int cancelledCount = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;
      if(OrderGetString(ORDER_SYMBOL) != symbol)
         continue;
      if((long)OrderGetInteger(ORDER_MAGIC) != magic)
         continue;
      MqlTradeRequest req;
      MqlTradeResult res;
      ZeroMemory(req);
      ZeroMemory(res);
      req.action = TRADE_ACTION_REMOVE;
      req.order = ticket;
      if(OrderSend(req, res) && (res.retcode == TRADE_RETCODE_DONE || res.retcode == TRADE_RETCODE_PLACED))
      {
         ArrayResize(cancelled, cancelledCount + 1);
         cancelled[cancelledCount] = ticket;
         cancelledCount++;
      }
   }
   Print(LogCancelledPending(cancelledCount));
   return cancelledCount;
}

#endif // ABF_ORDER_GATEWAY_MQH
