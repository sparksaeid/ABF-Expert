// ABF Expert - runtime lifecycle tick/timer/event wiring.
#ifndef ABF_RUNTIME_MQH
#define ABF_RUNTIME_MQH

#include "RuntimeState.mqh"
#include "RuntimePersist.mqh"
#include "RuntimeTradeTrack.mqh"
#include "RuntimeTradeUi.mqh"
#include "RuntimeScalp.mqh"
#include "RuntimeTfLines.mqh"
#include "RuntimePointer.mqh"
#include "RuntimePanel.mqh"
#include "RuntimeAutoClose.mqh"

void RtRuntimeInit()
{
   LineSetupClear(g_rtSetup);
   RrControlsReset(g_rtRrState);
   ToolRegistryInitBuiltins();
   BuildPanelLayout(g_rtPanelBase);
   PanelLoadState(_Symbol, RtAccount(), InpMagic, g_rtPanelState);
   ThemeApplyChart(ChartID(), g_rtDarkTheme);
   PanelDeletePanelObjects(ChartID());
   PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState);
   PanelApplyFontScale(ChartID(), InpFontScalePct);
   RtSetupDeleteAll(ChartID());
   RtAutoCloseReset();
   RtTradeTrackReset();
   RtScalpResetInteraction();
   RtTfLinesReset();
   g_rtPriceLockOn = false;
   g_rtQuickRrActive = 0;
   g_rtDragMode = 0;
   g_rtDdOffsetX = 0;
   g_rtDdOffsetY = 0;
   g_rtTrailResetPending = false;
   RtLoadRuntimeState();
   ObjectVisibilitySetAll(ChartID(), true);
   g_rtObjectsVisible = true;
   RtSyncPanelTexts();
   RtSyncPanelButtons();
   RtSyncLockIndicators();
   RtTfLinesInit();
   RtTradeLabelsRefresh();
   RtScalpSyncPendingLines();
   RtToolEngineRefreshAll(ChartID());
   g_rtNewsLastFetch = 0;
   g_rtNewsRetryPending = false;
   if(ToolRegistryIsEnabled("news"))
      RtFetchAndPlotNews();
   if(g_rtFreeScrollOn)
      PanelApplyScaleFix(ChartID(), true);
   for(int i = ObjectsTotal(ChartID()) - 1; i >= 0; i--)
   {
      string objname = ObjectName(ChartID(), i);
      if(StringFind(objname, "DDH_") == 0)
         ObjectSetInteger(ChartID(), objname, OBJPROP_ZORDER, 100000);
   }
   g_rtLastBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   ChartSetInteger(ChartID(), CHART_EVENT_MOUSE_MOVE, true);
   EventSetTimer(1);
}

void RtRuntimeDeinit()
{
   EventKillTimer();
   PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
   RtSaveRuntimeState();
   GlobalVariablesFlush();
}

datetime RtServerNow()
{
   datetime now = TimeTradeServer();
   return now > 0 ? now : TimeCurrent();
}

double RtRefreshDdState()
{
   long account = RtAccount();
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   MqlDateTime dt;
   TimeToStruct(RtServerNow(), dt);
   long dayKey = (long)dt.year * 10000 + dt.mon * 100 + dt.day;
   double dayBal = balance;
   long storedKey = 0;
   DdUpdateDayBalance(account, dayKey, balance, dayBal, storedKey);
   bool initChanged = false;
   double initBal = DdResolveInitialBalance(account, InpMagic, dayBal, initChanged);
   if(initChanged)
      RtSetTextIfPresent("PPUI_EDIT_INITBAL", DoubleToString(initBal, 2));
   double total = TotalDdPercent(equity, initBal);
   double daily = DailyDdPercent(equity, dayBal);
   g_rtLastDailyDd = daily;
   g_rtLastTotalDd = total;
   return daily;
}

void RtRuntimeTick()
{
   datetime barTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(barTime > 0 && g_rtLastBarTime > 0 && barTime != g_rtLastBarTime)
      RtToolEngineRefreshAll(ChartID());
   if(barTime > 0)
      g_rtLastBarTime = barTime;
   double daily = RtRefreshDdState();
   long account = RtAccount();
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   RtTradeUiSync();
   RtSetupUpdateLiveLabel();
   if(g_rtProfitLimitOn)
   {
      double plimit = RtBoxPoints("PPUI_EDIT_PLIMIT", InpDailyProfitLimit);
      ProfitLimitEvaluate(_Symbol, account, InpMagic, daily, plimit);
   }
   if(g_rtAutoCloseDdOn)
   {
      double ddLimit = RtBoxPoints("PPUI_EDIT_AUTOCLOSE", InpAutoCloseDailyPct);
      AutoCloseDdEvaluate(_Symbol, account, InpMagic, daily, ddLimit);
   }
   if(g_rtRiskGuardOn)
   {
      double riskPct = RtBoxPoints("PPUI_EDIT_RISKPCT", InpMaxLossPct);
      double floatingLossPct = balance > 0.0 ? (balance - equity) / balance * 100.0 : 0.0;
      RiskGuardEvaluate(_Symbol, InpMagic, true, floatingLossPct, riskPct);
   }
   if(g_rtTrailOn || g_rtPtrailOn)
   {
      double trailPts = RtBoxPoints("PPUI_EDIT_TRAIL", 150.0);
      double ptrailPts = RtBoxPoints("PPUI_EDIT_PTRAIL", 300.0);
      TrailingApply(_Symbol, InpMagic, RtPoint(), trailPts, ptrailPts, g_rtTrailOn, g_rtPtrailOn);
   }
   if(g_rtAutoCloseOn)
      RtAutoCloseTick();
   RtScalpSyncPendingLines();
   RtTfLinesTick();
   RtSyncLockIndicators();
   RtCheckTrailReset();
}

void RtRuntimeTimer()
{
   RtRefreshDdState();
   RtTradeUiSync();
   if(ToolRegistryIsEnabled("news") && g_rtNewsRetryPending && g_rtNewsLastFetch > 0 &&
      FfNewsRetryDue((int)(TimeCurrent() - g_rtNewsLastFetch)))
      RtFetchAndPlotNews();
   int periodSec = PeriodSeconds(PERIOD_CURRENT);
   datetime barTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   int remaining = periodSec - (int)(RtServerNow() - barTime);
   if(remaining < 0) remaining = 0;
   CandleTimerRender(ChartID(), ToolRegistryIsEnabled("candletimer"), remaining);
   MqlDateTime dt;
   TimeToStruct(RtServerNow(), dt);
   int serverNowSeconds = dt.hour * 3600 + dt.min * 60 + dt.sec;
   bool sessionShown = false;
   for(int s = 0; s < 3; s++)
   {
      if(!SessionCountdownVisible(s, serverNowSeconds))
         continue;
      string cname = SessionCountdownName();
      if(ObjectFind(ChartID(), cname) < 0)
         ObjectCreate(ChartID(), cname, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), cname, OBJPROP_XDISTANCE, 1440);
      ObjectSetInteger(ChartID(), cname, OBJPROP_YDISTANCE, 784);
      ObjectSetString(ChartID(), cname, OBJPROP_FONT, "Segoe UI Semibold");
      ObjectSetInteger(ChartID(), cname, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(ChartID(), cname, OBJPROP_COLOR, 16742697);
      ObjectSetInteger(ChartID(), cname, OBJPROP_ZORDER, 100000);
      ObjectSetString(ChartID(), cname, OBJPROP_TEXT,
                      SessionWindowText(s, SessionRemainingSeconds(s, serverNowSeconds)));
      sessionShown = true;
      break;
   }
   if(!sessionShown && ObjectFind(ChartID(), SessionCountdownName()) >= 0)
      ObjectDelete(ChartID(), SessionCountdownName());
}

void RtHandleTradeTransaction(const MqlTradeTransaction &trans)
{
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0)
      return;
   bool selected = HistoryDealSelect(trans.deal);
   if(selected)
   {
      string dealSymbol = HistoryDealGetString(trans.deal, DEAL_SYMBOL);
      long dealMagic = HistoryDealGetInteger(trans.deal, DEAL_MAGIC);
      long dealEntryRaw = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
      if(dealSymbol == _Symbol && dealMagic == InpMagic &&
         (dealEntryRaw == DEAL_ENTRY_OUT || dealEntryRaw == DEAL_ENTRY_OUT_BY || dealEntryRaw == DEAL_ENTRY_INOUT))
         g_rtTrailResetPending = true;
   }
   if(!g_rtShotOn || !selected)
      return;
   if(HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol)
      return;
   long dealEntry = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
   string eventKind = dealEntry == DEAL_ENTRY_IN ? "ENTRY" : "EXIT";
   string sideOutcome = "";
   if(dealEntry == DEAL_ENTRY_IN)
      sideOutcome = HistoryDealGetInteger(trans.deal, DEAL_TYPE) == DEAL_TYPE_BUY ? "BUY" : "SELL";
   else if(dealEntry == DEAL_ENTRY_OUT || dealEntry == DEAL_ENTRY_OUT_BY)
      sideOutcome = HistoryDealGetDouble(trans.deal, DEAL_PROFIT) >= 0.0 ? "WIN" : "LOSS";
   string tf = ToolTfName((ENUM_TIMEFRAMES)Period());
   string fileName = ScreenshotFileName(_Symbol, tf, TimeCurrent(), eventKind, sideOutcome, (ulong)trans.deal);
   Sleep(InpShotDelayMs);
   if(ScreenshotCapture(ChartID(), fileName))
      Print(ScreenshotLogLine(ScreenshotFolder(), fileName));
}

void RtRuntimeChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_KEYDOWN && lparam == 27 && g_rtScalpDragging)
   {
      RtScalpCancelDrag();
      return;
   }
   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      RtHandlePanelClick(sparam);
      if(ObjectFind(ChartID(), sparam) >= 0)
         ObjectSetInteger(ChartID(), sparam, OBJPROP_STATE, false);
      RtSyncPanelTexts();
      RtSyncPanelButtons();
      RtSyncLockIndicators();
      if(!g_rtScalpOn)
         RtScalpCancelDrag();
      PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
      RtSaveRuntimeState();
   }
   else if(id == CHARTEVENT_KEYDOWN && g_rtKeysOn)
   {
      string key = ShortToString((ushort)lparam);
      bool ctrl = (TerminalInfoInteger(TERMINAL_KEYSTATE_CONTROL) & 0x8000) != 0;
      bool shift = (TerminalInfoInteger(TERMINAL_KEYSTATE_SHIFT) & 0x8000) != 0;
      bool alt = (TerminalInfoInteger(TERMINAL_KEYSTATE_MENU) & 0x8000) != 0;
      if(HotkeyShouldActivateConfig(true, key, ctrl, shift, alt, InpHotkeyMod, InpHotkeys))
      {
         RtHandleHotkeyAction(key);
         RtSyncPanelTexts();
         RtSyncPanelButtons();
         RtSyncLockIndicators();
         PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
         RtSaveRuntimeState();
      }
   }
   else if(id == CHARTEVENT_OBJECT_DRAG)
   {
      if(!RtScalpHandlePendingDrag(sparam))
         RtSetupHandleObjectDrag(sparam);
   }
   else if(id == CHARTEVENT_OBJECT_ENDEDIT)
   {
      PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
      RtSaveRuntimeState();
   }
   else if(id == CHARTEVENT_MOUSE_MOVE)
   {
      RtHandleMouseMove(lparam, dparam, sparam);
      RtScalpHandleMouseMove(lparam, dparam, sparam);
   }
   else if(id == CHARTEVENT_CLICK)
   {
      RtScalpHandleClick(lparam, dparam);
   }
   else if(id == CHARTEVENT_CHART_CHANGE)
   {
      RtHandleChartChange();
   }
}


#endif // ABF_RUNTIME_MQH
