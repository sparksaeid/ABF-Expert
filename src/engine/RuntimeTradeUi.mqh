// ABF Expert - open-trade/pending labels and expanded DD overlay runtime sync (FR-019, FR-029/032).
#ifndef ABF_RUNTIME_TRADE_UI_MQH
#define ABF_RUNTIME_TRADE_UI_MQH

#include "RuntimeState.mqh"
#include "RuntimeTradeTrack.mqh"
#include "../entry/RrControls.mqh"
#include "../entry/TradeLabels.mqh"
#include "../risk/DrawdownOverlay.mqh"

void RtTradeDeleteObject(const string name)
{
   if(ObjectFind(ChartID(), name) >= 0)
      ObjectDelete(ChartID(), name);
}

void RtTradeTextObject(const string name, const string text, const datetime t, const double price,
                       const long textColor)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TEXT, 0, t, price);
   ObjectMove(chartId, name, 0, t, price);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, textColor);
   ObjectSetInteger(chartId, name, OBJPROP_ANCHOR, 4);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "");
}

void RtTradeRenderSlTp(const ulong ticket, const bool isBuy, const double entry, const double sl,
                       const double tp, const double volume, const datetime bodyTime,
                       const datetime headerTime, const double tickValue, const double tickSize,
                       const double balance)
{
   if(!InpShowTradeSLTP)
   {
      RtTradeDeleteObject(TradeSlLabelName(ticket));
      RtTradeDeleteObject(TradeSlHeaderName(ticket));
      RtTradeDeleteObject(TradeTpLabelName(ticket));
      return;
   }
   if(sl > 0.0)
   {
      double slUsd = TradeMoveUsd(isBuy, entry, sl, volume, tickValue, tickSize);
      double slPct = balance > 0.0 ? slUsd / balance * 100.0 : 0.0;
      RtTradeTextObject(TradeSlLabelName(ticket), TradeSlLabelText(sl, slUsd, slPct),
                        bodyTime, sl, TradeSignColor(slUsd));
      RtTradeTextObject(TradeSlHeaderName(ticket), TradeSlHeaderText(), headerTime, sl, 4536050);
   }
   else
   {
      RtTradeDeleteObject(TradeSlLabelName(ticket));
      RtTradeDeleteObject(TradeSlHeaderName(ticket));
   }
   if(tp > 0.0)
   {
      double tpUsd = TradeMoveUsd(isBuy, entry, tp, volume, tickValue, tickSize);
      double tpPct = balance > 0.0 ? tpUsd / balance * 100.0 : 0.0;
      RtTradeTextObject(TradeTpLabelName(ticket), TradeTpLabelText(tp, tpUsd, tpPct),
                        bodyTime, tp, TradeSignColor(tpUsd));
   }
   else
      RtTradeDeleteObject(TradeTpLabelName(ticket));
}

void RtTradeRenderOpenRr(const ulong ticket, const bool isBuy, const double entry, const double sl,
                         const double tp, const double livePrice, const double initialSl,
                         const datetime bodyTime)
{
   string name = RrControlsOpenTradeRrLabelName(ticket);
   if(!RrControlsShowOpenTradeRrLabel(InpShowLiveRR) || initialSl <= 0.0 || sl <= 0.0 ||
      tp <= 0.0 || livePrice <= 0.0)
   {
      RtTradeDeleteObject(name);
      return;
   }
   string text = TradeRrOpenText(isBuy, entry, sl, tp, livePrice, initialSl);
   if(text == "")
   {
      RtTradeDeleteObject(name);
      return;
   }
   double current = TradeRrCurrent(isBuy, entry, livePrice, initialSl);
   RtTradeTextObject(name, text, bodyTime, livePrice, TradeSignColor(current));
}

bool RtTradeTicketActiveOwn(const ulong ticket)
{
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      if(PositionGetTicket(p) != ticket)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         (long)PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return true;
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(OrderGetTicket(i) != ticket)
         continue;
      if(OrderGetString(ORDER_SYMBOL) == _Symbol &&
         (long)OrderGetInteger(ORDER_MAGIC) == InpMagic)
         return true;
   }
   return false;
}

void RtTradeSyncLabels()
{
   long chartId = ChartID();
   datetime barTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(barTime <= 0)
      barTime = TimeCurrent();
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
         (long)PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      bool isBuy = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      double entry = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl = PositionGetDouble(POSITION_SL);
      double tp = PositionGetDouble(POSITION_TP);
      double volume = PositionGetDouble(POSITION_VOLUME);
      datetime openTime = (datetime)PositionGetInteger(POSITION_TIME);
      double initialSl = RtTradeTrackInitialSl(ticket);
      if(initialSl <= 0.0)
         initialSl = sl;
      RtTradeRenderSlTp(ticket, isBuy, entry, sl, tp, volume, barTime, openTime,
                        tickValue, tickSize, balance);
      double livePrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      RtTradeRenderOpenRr(ticket, isBuy, entry, sl, tp, livePrice, initialSl, barTime);
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;
      if(OrderGetString(ORDER_SYMBOL) != _Symbol ||
         (long)OrderGetInteger(ORDER_MAGIC) != InpMagic)
         continue;
      long orderType = OrderGetInteger(ORDER_TYPE);
      if(orderType != ORDER_TYPE_BUY_LIMIT && orderType != ORDER_TYPE_SELL_LIMIT &&
         orderType != ORDER_TYPE_BUY_STOP && orderType != ORDER_TYPE_SELL_STOP)
         continue;
      bool isBuy = orderType == ORDER_TYPE_BUY_LIMIT || orderType == ORDER_TYPE_BUY_STOP;
      double entry = OrderGetDouble(ORDER_PRICE_OPEN);
      double sl = OrderGetDouble(ORDER_SL);
      double tp = OrderGetDouble(ORDER_TP);
      double volume = OrderGetDouble(ORDER_VOLUME_CURRENT);
      datetime setupTime = (datetime)OrderGetInteger(ORDER_TIME_SETUP);
      RtTradeRenderSlTp(ticket, isBuy, entry, sl, tp, volume, barTime, setupTime,
                        tickValue, tickSize, balance);
      RtTradeDeleteObject(RrControlsOpenTradeRrLabelName(ticket));
   }
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, "PP_RTXT_") != 0)
         continue;
      ulong ticket = TradeLabelTicketFromName(name);
      if(ticket == 0 || !RtTradeTicketActiveOwn(ticket))
         ObjectDelete(chartId, name);
   }
}

void RtTradeOpenStats(int &openCount, int &elapsedSeconds, double &floatingPct, double &floatingUsd)
{
   openCount = 0;
   long earliest = 0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
         (long)PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      openCount++;
      long openTime = (long)PositionGetInteger(POSITION_TIME);
      if(openTime > 0 && (earliest == 0 || openTime < earliest))
         earliest = openTime;
   }
   elapsedSeconds = 0;
   if(openCount > 0 && earliest > 0)
      elapsedSeconds = MathMax(0, (int)(TimeCurrent() - earliest));
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   floatingUsd = equity - balance;
   floatingPct = balance > 0.0 ? floatingUsd / balance * 100.0 : 0.0;
}

void RtTradeLabelsRefresh()
{
   RtTradeTrackSync();
   RtTradeSyncLabels();
}

void RtTradeUiSync()
{
   RtTradeLabelsRefresh();
   int openCount = 0;
   int elapsedSeconds = 0;
   double floatingPct = 0.0;
   double floatingUsd = 0.0;
   RtTradeOpenStats(openCount, elapsedSeconds, floatingPct, floatingUsd);
   DdOverlayRenderTrades(ChartID(), g_rtLastDailyDd, g_rtLastTotalDd, g_rtDdOffsetX, g_rtDdOffsetY,
                         openCount, elapsedSeconds, floatingPct, floatingUsd);
}

#endif // ABF_RUNTIME_TRADE_UI_MQH
