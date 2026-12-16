// ABF Expert - runtime lifecycle tick/timer/event wiring.
#ifndef ABF_RUNTIME_MQH
#define ABF_RUNTIME_MQH

#include "RuntimeState.mqh"
#include "RuntimePanel.mqh"

void RtRuntimeInit()
{
   LineSetupClear(g_rtSetup);
   RrControlsReset(g_rtRrState);
   ToolRegistryInitBuiltins();
   BuildPanelLayout(g_rtPanelBase);
   PanelLoadState(_Symbol, RtAccount(), InpMagic, g_rtPanelState);
   PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState);
   g_rtProfitLimitOn = StateGetBool(RtKey("plon"), false);
   g_rtRiskGuardOn = StateGetBool(RtKey("riskguard"), false);
   g_rtTrailOn = StateGetBool(RtKey("trailon"), false);
   g_rtPtrailOn = StateGetBool(RtKey("ptrailon"), false);
   g_rtAutoCloseOn = StateGetBool(RtKey("autoclose"), false);
   g_rtKeysOn = StateGetBool(RtKey("keys"), InpKeysDefaultOn);
   g_rtSoundOn = StateGetBool(RtKey("sound"), InpSoundOnSessions);
   EventSetTimer(1);
}

void RtRuntimeDeinit()
{
   EventKillTimer();
   PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
   StateSetBool(RtKey("trailon"), g_rtTrailOn);
   StateSetBool(RtKey("ptrailon"), g_rtPtrailOn);
   StateSetBool(RtKey("autoclose"), g_rtAutoCloseOn);
   StateSetBool(RtKey("keys"), g_rtKeysOn);
}

void RtRuntimeTick()
{
   long account = RtAccount();
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double initBal = StateGetDouble(StateAccountInitBalanceKey(account, InpMagic),
                                  InpInitialBalance > 0.0 ? InpInitialBalance : balance);
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   long dayKey = (long)dt.year * 10000 + dt.mon * 100 + dt.day;
   double dayBal = balance;
   long storedKey = 0;
   DdUpdateDayBalance(account, dayKey, balance, dayBal, storedKey);
   double total = TotalDdPercent(equity, initBal);
   double daily = DailyDdPercent(equity, dayBal);
   DdOverlayRender(ChartID(), daily, total, 0, 0);
   if(g_rtProfitLimitOn)
      ProfitLimitEvaluate(_Symbol, account, InpMagic, daily, InpDailyProfitLimit);
   if(g_rtAutoCloseDdOn)
      AutoCloseDdEvaluate(_Symbol, account, InpMagic, daily, InpAutoCloseDailyPct);
   if(g_rtRiskGuardOn)
   {
      double floatingLossPct = balance > 0.0 ? (balance - equity) / balance * 100.0 : 0.0;
      RiskGuardEvaluate(_Symbol, InpMagic, true, floatingLossPct, InpMaxLossPct);
   }
   if(g_rtTrailOn || g_rtPtrailOn)
      TrailingApply(_Symbol, InpMagic, RtPoint(), 150.0, 300.0, g_rtTrailOn, g_rtPtrailOn);
}

void RtRuntimeTimer()
{
   int periodSec = PeriodSeconds(PERIOD_CURRENT);
   datetime barTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   int remaining = periodSec - (int)(TimeCurrent() - barTime);
   if(remaining < 0) remaining = 0;
   CandleTimerRender(ChartID(), ToolRegistryIsEnabled("candletimer"), remaining);
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int serverNow = dt.hour * 60 + dt.min;
   for(int s = 0; s < 3; s++)
   {
      if(!SessionCountdownVisible(s, serverNow))
         continue;
      string cname = SessionCountdownName();
      if(ObjectFind(ChartID(), cname) < 0)
         ObjectCreate(ChartID(), cname, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), cname, OBJPROP_XDISTANCE, 1440);
      ObjectSetInteger(ChartID(), cname, OBJPROP_YDISTANCE, 784);
      ObjectSetString(ChartID(), cname, OBJPROP_FONT, "Segoe UI Semibold");
      ObjectSetInteger(ChartID(), cname, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(ChartID(), cname, OBJPROP_COLOR, 16742697);
      ObjectSetString(ChartID(), cname, OBJPROP_TEXT,
                      SessionWindowText(s, SessionRemainingSeconds(s, serverNow)));
      break;
   }
}

void RtHandleTradeTransaction(const MqlTradeTransaction &trans)
{
   if(!g_rtShotOn || trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0)
      return;
   if(!HistoryDealSelect(trans.deal))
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
   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      RtHandlePanelClick(sparam);
      if(ObjectFind(ChartID(), sparam) >= 0)
         ObjectSetInteger(ChartID(), sparam, OBJPROP_STATE, false);
   }
   else if(id == CHARTEVENT_KEYDOWN && g_rtKeysOn)
   {
      string key = ShortToString((ushort)lparam);
      if(HotkeyShouldActivate(true, key, false, false, false, InpHotkeyMod) ||
         HotkeyShouldActivate(true, key, true, true, false, InpHotkeyMod) ||
         HotkeyShouldActivate(true, key, false, false, true, InpHotkeyMod))
         RtHandleHotkeyAction(key);
   }
   else if(id == CHARTEVENT_OBJECT_ENDEDIT)
   {
      PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
   }
}


#endif // ABF_RUNTIME_MQH
