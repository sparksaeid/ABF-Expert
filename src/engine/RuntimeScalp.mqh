// ABF Expert - SCALP DRAG chart gesture, risk-lock refusal and resting pending line modify (FR-020/021/033).
#ifndef ABF_RUNTIME_SCALP_MQH
#define ABF_RUNTIME_SCALP_MQH

#include "RuntimeState.mqh"
#include "RuntimePersist.mqh"
#include "RuntimeTradeUi.mqh"
#include "../entry/ScalpDrag.mqh"
#include "../entry/Sizing.mqh"
#include "../entry/OrderGateway.mqh"
#include "../panel/PanelControls.mqh"
#include "../risk/ProfitLimit.mqh"
#include "../risk/AutoCloseDD.mqh"

void RtScalpSyncPendingLines();

bool RtScalpPointInObject(const string name, const int x, const int y)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      return false;
   int ox = (int)ObjectGetInteger(chartId, name, OBJPROP_XDISTANCE);
   int oy = (int)ObjectGetInteger(chartId, name, OBJPROP_YDISTANCE);
   int w = (int)ObjectGetInteger(chartId, name, OBJPROP_XSIZE);
   int h = (int)ObjectGetInteger(chartId, name, OBJPROP_YSIZE);
   if(w <= 0 || h <= 0)
   {
      for(int i = 0; i < ArraySize(g_rtPanelBase); i++)
         if(g_rtPanelBase[i].name == name)
         {
            w = g_rtPanelBase[i].width;
            h = g_rtPanelBase[i].height;
            break;
         }
   }
   if(w <= 0 || h <= 0)
      return false;
   return x >= ox && x <= ox + w && y >= oy && y <= oy + h;
}

bool RtScalpPointBlocked(const int x, const int y)
{
   string names[6] = {"PPUI_BG", "ABF_OBJ_BTN", "ABF_SHIFTMARK",
                      "ABF_TELEGRAM_TAG", "ABF_TOGGLE_BTN", "DDH_BOX"};
   for(int i = 0; i < 6; i++)
      if(RtScalpPointInObject(names[i], x, y))
         return true;
   return RtScalpPointInObject("DDH_GRIP", x, y);
}

void RtScalpLineDraw(const string name, const double price, const long lineColor, const string tip)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(chartId, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, 0);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, true);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tip);
}

bool RtScalpFindOrder(const ulong ticket)
{
   for(int i = OrdersTotal() - 1; i >= 0; i--)
      if(OrderGetTicket(i) == ticket)
         return true;
   return false;
}

bool RtScalpIsPendingType(const long orderType)
{
   return orderType == ORDER_TYPE_BUY_LIMIT || orderType == ORDER_TYPE_SELL_LIMIT ||
          orderType == ORDER_TYPE_BUY_STOP || orderType == ORDER_TYPE_SELL_STOP;
}

bool RtScalpPendingActive(const ulong ticket)
{
   if(ticket == 0 || !RtScalpFindOrder(ticket))
      return false;
   if(OrderGetString(ORDER_SYMBOL) != _Symbol ||
      (long)OrderGetInteger(ORDER_MAGIC) != InpMagic)
      return false;
   if(!RtScalpIsPendingType(OrderGetInteger(ORDER_TYPE)))
      return false;
   return ScalpIsQuickComment(OrderGetString(ORDER_COMMENT));
}

void RtScalpSyncPendingLines()
{
   long chartId = ChartID();
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;
      if(OrderGetString(ORDER_SYMBOL) != _Symbol ||
         (long)OrderGetInteger(ORDER_MAGIC) != InpMagic)
         continue;
      if(!RtScalpIsPendingType(OrderGetInteger(ORDER_TYPE)))
         continue;
      if(!ScalpIsQuickComment(OrderGetString(ORDER_COMMENT)))
         continue;
      double entry = OrderGetDouble(ORDER_PRICE_OPEN);
      double sl = OrderGetDouble(ORDER_SL);
      RtScalpLineDraw(ScalpPendingEntryLineName(ticket), entry, 3813677,
                      "SCALP entry - drag to move");
      if(sl > 0.0)
         RtScalpLineDraw(ScalpPendingSlLineName(ticket), sl, 5852403,
                         "SCALP stop loss - drag to move");
      else if(ObjectFind(chartId, ScalpPendingSlLineName(ticket)) >= 0)
         ObjectDelete(chartId, ScalpPendingSlLineName(ticket));
   }
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, "PP_QLINE_") != 0)
         continue;
      ulong ticket = ScalpPendingTicketFromLineName(name);
      if(ticket == 0 || !RtScalpPendingActive(ticket))
         ObjectDelete(chartId, name);
   }
}

bool RtScalpHandlePendingDrag(const string name)
{
   if(StringFind(name, "PP_QLINE_") != 0)
      return false;
   ulong ticket = ScalpPendingTicketFromLineName(name);
   if(ticket == 0 || !RtScalpPendingActive(ticket))
   {
      RtScalpSyncPendingLines();
      return true;
   }
   double dragged = ObjectGetDouble(ChartID(), name, OBJPROP_PRICE, 0);
   if(dragged <= 0.0)
      return true;
   double oldEntry = OrderGetDouble(ORDER_PRICE_OPEN);
   double oldSl = OrderGetDouble(ORDER_SL);
   double oldTp = OrderGetDouble(ORDER_TP);
   string comment = RestingPendingComment(OrderGetString(ORDER_COMMENT));
   double newEntry = oldEntry;
   double newSl = oldSl;
   double newTp = oldTp;
   if(StringFind(name, "PP_QLINE_ENTRY_") == 0)
      RestingEntryLineDrag(oldEntry, oldSl, oldTp, dragged - oldEntry, newEntry, newSl, newTp);
   else
      RestingSlLineDrag(oldEntry, oldTp, dragged, newEntry, newSl, newTp);
   int retcode = 0;
   OrderGatewayModifyPending(ticket, newEntry, newSl, newTp, comment, retcode);
   RtScalpSyncPendingLines();
   RtTradeSyncLabels();
   return true;
}

void RtScalpFinishDrag(const int releaseX, const int releaseY)
{
   if(!g_rtScalpDragging)
      return;
   g_rtScalpDragging = false;
   int dy = releaseY - g_rtScalpStartY;
   if(!ScalpDragAccepted(dy, InpQuickMinPx))
      return;
   int snapDy = ScalpSnapDyPx(dy, InpQuickSnapPx);
   double entryPrice = g_rtScalpEntryPrice;
   double slPrice = 0.0;
   int subwindow = 0;
   datetime barTime = 0;
   if(!ChartXYToTimePrice(ChartID(), g_rtScalpStartX, g_rtScalpStartY + snapDy,
                          subwindow, barTime, slPrice) || slPrice <= 0.0)
   {
      if(!ChartXYToTimePrice(ChartID(), releaseX, releaseY, subwindow, barTime, slPrice) ||
         slPrice <= 0.0)
         return;
   }
   double point = RtPoint();
   if(entryPrice <= 0.0 || point <= 0.0 || MathAbs(slPrice - entryPrice) < point)
      return;
   bool isBuy = slPrice < entryPrice;
   bool profitLocked = g_rtProfitLimitOn && ProfitLimitLocked(_Symbol, RtAccount());
   bool ddLocked = g_rtAutoCloseDdOn && AutoCloseDdLocked(_Symbol, RtAccount());
   if(ScalpDragBlockedByRiskLocks(profitLocked, ddLocked))
   {
      string locks = "";
      double plimit = RtBoxPoints("PPUI_EDIT_PLIMIT", InpDailyProfitLimit);
      double ddLimit = RtBoxPoints("PPUI_EDIT_AUTOCLOSE", InpAutoCloseDailyPct);
      if(!OrderGatewayRiskLockAllows(profitLocked, ddLocked, plimit, ddLimit, locks))
         OrderGatewayEmitFailure(locks);
      return;
   }
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double valuePerPoint = tickSize > 0.0 ? tickValue * point / tickSize : 0.0;
   double slPoints = MathAbs(entryPrice - slPrice) / point;
   string lotsRaw = ObjectGetString(ChartID(), "PPUI_EDIT_SIZE", OBJPROP_TEXT);
   bool parsed = false;
   double lots = SizingActionLots(g_rtSizeMode, lotsRaw, AccountInfoDouble(ACCOUNT_EQUITY),
                                  slPoints, valuePerPoint, RtVolumeStep(), RtMinLot(), RtMaxLot(), parsed);
   if(!parsed || lots <= 0.0)
      lots = InpDefaultLot;
   string qrRaw = ObjectGetString(ChartID(), "PPUI_EDIT_QR", OBJPROP_TEXT);
   double rr = ScalpActionRr(qrRaw);
   double spreadPoints = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double tpPrice = ScalpTpPrice(isBuy, entryPrice, slPrice, rr, point, spreadPoints);
   string comment = OrderComment(ABF_COMMENT_QUICK, RtAccount());
   int retcode = 0;
   string brokerText = "";
   ulong ticket = 0;
   bool ok = OrderGatewaySendScalp(isBuy, lots, entryPrice, slPrice, tpPrice, _Symbol,
                                   comment, InpMagic, retcode, brokerText, ticket);
   if(!ok)
   {
      OrderGatewayEmitFailure(OrderGatewayFailureMessage(retcode, 0));
      return;
   }
   if(ScalpArmShouldTurnOff(ok))
   {
      g_rtScalpOn = false;
      PanelSetButtonActiveColor(ChartID(), "PPUI_BTN_SCALP", false);
      StateSetBool(RtKey("scalp"), false);
      RtSaveRuntimeState();
   }
   RtScalpSyncPendingLines();
   RtTradeSyncLabels();
}

void RtScalpHandleMouseMove(const long lparam, const double dparam, const string sparam)
{
   int x = (int)lparam;
   int y = (int)dparam;
   int flags = (int)StringToInteger(sparam);
   bool left = (flags & 1) != 0;
   if(!left)
   {
      if(g_rtScalpDragging)
         RtScalpFinishDrag(x, y);
      g_rtMouseLeftDown = false;
      g_rtMouseX = x;
      g_rtMouseY = y;
      g_rtMouseKnown = true;
      return;
   }
   if(!g_rtMouseLeftDown)
   {
      int sx = g_rtMouseKnown ? g_rtMouseX : x;
      int sy = g_rtMouseKnown ? g_rtMouseY : y;
      if(g_rtScalpOn && g_rtDragMode == 0 &&
         !RtScalpPointBlocked(sx, sy) && !RtScalpPointBlocked(x, y))
      {
         int subwindow = 0;
         datetime barTime = 0;
         double price = 0.0;
         if(ChartXYToTimePrice(ChartID(), sx, sy, subwindow, barTime, price) && price > 0.0)
         {
            g_rtScalpDragging = true;
            g_rtScalpStartX = sx;
            g_rtScalpStartY = sy;
            g_rtScalpEntryPrice = price;
         }
      }
      g_rtMouseLeftDown = true;
   }
   g_rtMouseX = x;
   g_rtMouseY = y;
   g_rtMouseKnown = true;
}

void RtScalpHandleClick(const long lparam, const double dparam)
{
   if(g_rtScalpDragging)
      RtScalpFinishDrag((int)lparam, (int)dparam);
}

void RtScalpCancelDrag()
{
   g_rtScalpDragging = false;
   g_rtMouseLeftDown = false;
}

void RtScalpResetInteraction()
{
   g_rtScalpDragging = false;
   g_rtMouseKnown = false;
   g_rtMouseLeftDown = false;
}

#endif // ABF_RUNTIME_SCALP_MQH
