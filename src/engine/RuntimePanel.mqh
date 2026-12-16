// ABF Expert - runtime panel/hotkey action router.
#ifndef ABF_RUNTIME_PANEL_MQH
#define ABF_RUNTIME_PANEL_MQH

#include "RuntimeState.mqh"
#include "ToolEngine.mqh"

void RtHandleToolButton(const string name)
{
   string toolId = "";
   if(name == "PPUI_BTN_TLINES") toolId = "trendlines";
   else if(name == "PPUI_BTN_EMA") toolId = "ema";
   else if(name == "PPUI_BTN_FIBO") toolId = "fibonacci";
   else if(name == "PPUI_BTN_POC") toolId = "poc";
   else if(name == "PPUI_BTN_FVG") toolId = "fvg";
   else if(name == "PPUI_BTN_IFVG") toolId = "ifvg";
   else if(name == "PPUI_BTN_BOS") toolId = "structure";
   else if(name == "PPUI_BTN_CHOCH") toolId = "structure";
   else if(name == "PPUI_BTN_OB") toolId = "orderblock";
   else if(name == "PPUI_BTN_ZONES") toolId = "supplydemand";
   else if(name == "PPUI_BTN_RSIDIV") toolId = "rsidiv";
   else if(name == "PPUI_BTN_CTIMER") toolId = "candletimer";
   else if(name == "PPUI_BTN_NEWS") toolId = "news";
   else if(name == "PPUI_BTN_ICHI") toolId = "ichimoku";
   else if(name == "PPUI_BTN_LEVELS") toolId = "keylevels";
   else if(name == "PPUI_BTN_SESSIONS") toolId = "sessions";
   if(toolId == "")
      return;
   int state = ToolRegistryOnButtonClick(ChartID(), toolId);
   RtToolEngineSync(ChartID(), toolId, state == 1);
   PanelSetButtonActiveColor(ChartID(), name, state == 1);
}

void RtSetEditText(const string objectName, const string text)
{
   if(ObjectFind(ChartID(), objectName) >= 0)
      ObjectSetString(ChartID(), objectName, OBJPROP_TEXT, text);
}

void RtStepBox(const string editName, const string kind, const int direction)
{
   string raw = ObjectGetString(ChartID(), editName, OBJPROP_TEXT);
   string next = raw;
   if(kind == "SIZE")
      next = SizingStepOtherText(raw, g_rtSizeMode, direction);
   else if(kind == "SL" || kind == "TP")
      next = InputStepPointsText(raw, direction);
   else if(kind == "QR")
      next = InputRrStepText(raw, direction);
   // shortcut: stepper deltas for trail/auto-close/limit/risk/initial-balance are not captured;
   // upgrade when a stepper observation exists for that field.
   RtSetEditText(editName, next);
}

void RtHandleStepper(const string name)
{
   int direction = StringFind(name, "_P") > 0 ? 1 : -1;
   if(name == "PPUI_STP_SIZE_M" || name == "PPUI_STP_SIZE_P")
      RtStepBox("PPUI_EDIT_SIZE", "SIZE", direction);
   else if(name == "PPUI_STP_SL_M" || name == "PPUI_STP_SL_P")
      RtStepBox("PPUI_EDIT_SL", "SL", direction);
   else if(name == "PPUI_STP_TP_M" || name == "PPUI_STP_TP_P")
      RtStepBox("PPUI_EDIT_TP", "TP", direction);
   else if(name == "PPUI_STP_QR_M" || name == "PPUI_STP_QR_P")
      RtStepBox("PPUI_EDIT_QR", "QR", direction);
   else if(name == "PPUI_STP_TRAIL_M" || name == "PPUI_STP_TRAIL_P")
      RtStepBox("PPUI_EDIT_TRAIL", "TRAIL", direction);
   else if(name == "PPUI_STP_PTRAIL_M" || name == "PPUI_STP_PTRAIL_P")
      RtStepBox("PPUI_EDIT_PTRAIL", "PTRAIL", direction);
   else if(name == "PPUI_STP_AP_M" || name == "PPUI_STP_AP_P")
      RtStepBox("PPUI_EDIT_APARTIAL", "AP", direction);
   else if(name == "PPUI_STP_AC_M" || name == "PPUI_STP_AC_P")
      RtStepBox("PPUI_EDIT_AUTOCLOSE", "AC", direction);
   else if(name == "PPUI_STP_PL_M" || name == "PPUI_STP_PL_P")
      RtStepBox("PPUI_EDIT_PLIMIT", "PL", direction);
   else if(name == "PPUI_STP_RISK_M" || name == "PPUI_STP_RISK_P")
      RtStepBox("PPUI_EDIT_RISKPCT", "RISK", direction);
   else if(name == "PPUI_STP_DDD_M" || name == "PPUI_STP_DDD_P")
      RtStepBox("PPUI_EDIT_DD_DAILY", "DDD", direction);
   else if(name == "PPUI_STP_DDM_M" || name == "PPUI_STP_DDM_P")
      RtStepBox("PPUI_EDIT_DD_MAX", "DDM", direction);
   else if(name == "PPUI_STP_BAL_M" || name == "PPUI_STP_BAL_P")
      RtStepBox("PPUI_EDIT_INITBAL", "BAL", direction);
}

void RtFetchAndPlotNews()
{
   string body = "";
   string headers = "";
   int code = FfNewsRequest(body, headers);
   g_rtNewsLastFetch = TimeCurrent();
   if(code <= 0)
   {
      Print(FfNewsFailureLog(4014));
      return;
   }
   int events = 0;
   int lines = 0;
   FfNewsPlotSelected(ChartID(), body, InpNewsIncludeMedium, events, lines);
   Print(FfNewsLoadedFreshLog(events));
}

void RtHandlePanelClick(const string name)
{
   if(name == "ABF_TOGGLE_BTN")
   {
      PanelToggleHidden(ChartID(), g_rtPanelBase, g_rtPanelState);
      return;
   }
   if(name == "ABF_OBJ_BTN")
   {
      g_rtObjectsVisible = !g_rtObjectsVisible;
      ObjectVisibilitySetAll(ChartID(), g_rtObjectsVisible);
      return;
   }
   if(name == "PPUI_BTN_ZM") { PanelZoomStep(g_rtPanelState, -1); PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_BTN_ZP") { PanelZoomStep(g_rtPanelState, 1); PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(StringFind(name, "PPUI_SECB_") == 0 || StringFind(name, "PPUI_SEC_") == 0)
   {
      int section = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0';
      PanelToggleSection(ChartID(), g_rtPanelBase, g_rtPanelState, section);
      return;
   }
   if(name == "PPUI_SECX_OPEN") { PanelExpandAll(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_SECX_CLOSE") { PanelCollapseAll(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_BTN_SCALP")
   {
      g_rtScalpOn = !g_rtScalpOn;
      PanelSetButtonActiveColor(ChartID(), name, g_rtScalpOn);
      return;
   }
   if(StringFind(name, "PPUI_STP_") == 0)
   {
      RtHandleStepper(name);
      return;
   }
   if(name == "PPUI_BTN_LOT") { g_rtSizeMode = ABF_SIZE_LOT; return; }
   if(name == "PPUI_BTN_PCT") { g_rtSizeMode = ABF_SIZE_PCT; return; }
   if(name == "PPUI_BTN_USD") { g_rtSizeMode = ABF_SIZE_USD; return; }
   if(name == "PPUI_BTN_PBUY" || name == "PPUI_BTN_PSELL")
   {
      bool buy = name == "PPUI_BTN_PBUY";
      double live = RtLivePrice(buy);
      double slPts = RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL);
      double tpPts = RtBoxPoints("PPUI_EDIT_TP", InpDefaultTP);
      LineSetupTogglePending(buy, live, slPts, tpPts, RtPoint(), InpPendingOffset, g_rtSetup);
      return;
   }
   if(name == "PPUI_BTN_MARKET")
   {
      double live = RtLivePrice(g_rtMarketBuy);
      EntryMarketToggle(g_rtMarketBuy, live, RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL),
                        RtBoxPoints("PPUI_EDIT_TP", InpDefaultTP), RtPoint(), g_rtSetup);
      return;
   }
   if(name == "PPUI_BTN_DIR")
   {
      EntryDirToggle(g_rtMarketBuy);
      ObjectSetString(ChartID(), "PPUI_BTN_DIR", OBJPROP_TEXT, EntryDirText(g_rtMarketBuy));
      return;
   }
   if(name == "PPUI_BTN_CANCELP")
   {
      ulong cancelled[];
      OrderGatewayCancelAllPending(_Symbol, InpMagic, cancelled);
      return;
   }
   if(name == "PPUI_BTN_SET")
   {
      bool hasType = g_rtSetup.active;
      bool hasLines = g_rtSetup.hasEntryLine || g_rtSetup.mode == ABF_ENTRY_MARKET;
      string message = "";
      if(!OrderGatewayValidateRequest(hasType, hasLines, message))
      {
         OrderGatewayEmitFailure(message);
         return;
      }
      string locks = "";
      double plimit = RtBoxPoints("PPUI_EDIT_PLIMIT", InpDailyProfitLimit);
      double ddLimit = RtBoxPoints("PPUI_EDIT_AUTOCLOSE", InpAutoCloseDailyPct);
      if(!OrderGatewayRiskLockAllows(g_rtProfitLimitOn && ProfitLimitLocked(_Symbol, RtAccount()),
                                     g_rtAutoCloseDdOn && AutoCloseDdLocked(_Symbol, RtAccount()),
                                     plimit, ddLimit, locks))
      {
         OrderGatewayEmitFailure(locks);
         return;
      }
      string lotsRaw = ObjectGetString(ChartID(), "PPUI_EDIT_SIZE", OBJPROP_TEXT);
      double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
      double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      double valuePerPoint = tickSize > 0.0 ? tickValue * RtPoint() / tickSize : 0.0;
      double slPts = RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL);
      bool parsed = false;
      double lots = SizingActionLots(g_rtSizeMode, lotsRaw, AccountInfoDouble(ACCOUNT_EQUITY),
                                     slPts, valuePerPoint, RtVolumeStep(), RtMinLot(), RtMaxLot(), parsed);
      if(!parsed)
         return;
      double price = g_rtSetup.mode == ABF_ENTRY_MARKET ? RtLivePrice(g_rtSetup.isBuy) : g_rtSetup.entry;
      string comment = OrderComment(g_rtSetup.mode == ABF_ENTRY_MARKET ? ABF_COMMENT_MARKET:
                                    (g_rtSetup.isBuy ? ABF_COMMENT_PENDBUY : ABF_COMMENT_PENDSELL),
                                    RtAccount());
      int retcode = 0; string brokerText = ""; ulong ticket = 0;
      bool ok = OrderGatewaySend(g_rtSetup.isBuy, g_rtSetup.mode == ABF_ENTRY_MARKET, lots, price,
                                 g_rtSetup.sl, g_rtSetup.tp, _Symbol, comment, InpMagic,
                                 retcode, brokerText, ticket);
      if(!ok)
         OrderGatewayEmitFailure(OrderGatewayFailureMessage(retcode, 0));
      return;
   }
   if(name == "PPUI_BTN_CLOSE25") { PartialCloseApply(_Symbol, InpMagic, 25, RtVolumeStep(), RtMinLot()); return; }
   if(name == "PPUI_BTN_CLOSE50") { PartialCloseApply(_Symbol, InpMagic, 50, RtVolumeStep(), RtMinLot()); return; }
   if(name == "PPUI_BTN_CLOSE75") { PartialCloseApply(_Symbol, InpMagic, 75, RtVolumeStep(), RtMinLot()); return; }
   if(name == "PPUI_BTN_CLOSE100") { PartialCloseApply(_Symbol, InpMagic, 100, RtVolumeStep(), RtMinLot()); return; }
   if(name == "PPUI_BTN_CLOSEWIN") { SelectiveCloseApply(_Symbol, InpMagic, true); return; }
   if(name == "PPUI_BTN_CLOSELOSS") { SelectiveCloseApply(_Symbol, InpMagic, false); return; }
   if(name == "PPUI_BTN_RISKFREE") { RiskFreeApply(_Symbol, InpMagic, RtPoint(), 42.0, InpExtraCostPoints, 0.0); return; }
   if(name == "PPUI_BTN_TRAIL") { g_rtTrailOn = !g_rtTrailOn; PanelSetButtonActiveColor(ChartID(), name, g_rtTrailOn); return; }
   if(name == "PPUI_BTN_PTRAIL") { g_rtPtrailOn = !g_rtPtrailOn; PanelSetButtonActiveColor(ChartID(), name, g_rtPtrailOn); return; }
   if(name == "PPUI_BTN_APARTIAL") { g_rtAutoCloseOn = !g_rtAutoCloseOn; PanelSetButtonActiveColor(ChartID(), name, g_rtAutoCloseOn); return; }
   if(name == "PPUI_BTN_PLIMIT") { g_rtProfitLimitOn = !g_rtProfitLimitOn; PanelSetButtonActiveColor(ChartID(), name, g_rtProfitLimitOn); return; }
   if(name == "PPUI_BTN_RISKGUARD") { g_rtRiskGuardOn = !g_rtRiskGuardOn; PanelSetButtonActiveColor(ChartID(), name, g_rtRiskGuardOn); return; }
   if(name == "PPUI_BTN_AUTOCLOSE") { g_rtAutoCloseDdOn = !g_rtAutoCloseDdOn; PanelSetButtonActiveColor(ChartID(), name, g_rtAutoCloseDdOn); return; }
   if(name == "PPUI_BTN_FREE")
   {
      g_rtFreeScrollOn = !g_rtFreeScrollOn;
      PanelApplyScaleFix(ChartID(), g_rtFreeScrollOn);
      PanelSetButtonActiveColor(ChartID(), name, g_rtFreeScrollOn);
      return;
   }
   if(name == "PPUI_BTN_TVDARK" || name == "PPUI_BTN_TVLIGHT")
   {
      g_rtDarkTheme = name == "PPUI_BTN_TVDARK";
      ThemeApplyChart(ChartID(), g_rtDarkTheme);
      return;
   }
   if(name == "PPUI_BTN_SOUND")
   {
      g_rtSoundOn = !g_rtSoundOn;
      SoundSetEnabled(_Symbol, RtAccount(), g_rtSoundOn);
      PanelSetButtonActiveColor(ChartID(), name, g_rtSoundOn);
      return;
   }
   if(name == "PPUI_BTN_KEYS")
   {
      g_rtKeysOn = !g_rtKeysOn;
      PanelSetButtonActiveColor(ChartID(), name, g_rtKeysOn);
      return;
   }
   if(name == "PPUI_BTN_SHOT")
   {
      g_rtShotOn = !g_rtShotOn;
      PanelSetButtonActiveColor(ChartID(), name, g_rtShotOn);
      return;
   }
   if(name == "PPUI_BTN_NEWS")
   {
      bool enabled = ToolRegistryIsEnabled("news");
      int state = ToolRegistryOnButtonClick(ChartID(), "news");
      if(state != 1 && enabled == false)
         RtFetchAndPlotNews();
      PanelSetButtonActiveColor(ChartID(), name, state == 1);
      return;
   }
   RtHandleToolButton(name);
}

void RtHandleHotkeyAction(const string key)
{
   string action = HotkeyActionForKey(key);
   if(action == "P.BUY") RtHandlePanelClick("PPUI_BTN_PBUY");
   else if(action == "P.SELL") RtHandlePanelClick("PPUI_BTN_PSELL");
   else if(action == "MARKET") RtHandlePanelClick("PPUI_BTN_MARKET");
   else if(action == "DIR") RtHandlePanelClick("PPUI_BTN_DIR");
   else if(action == "SET") RtHandlePanelClick("PPUI_BTN_SET");
   else if(action == "CANCEL") RtHandlePanelClick("PPUI_BTN_CANCELP");
   else if(action == "CLOSE 25%") RtHandlePanelClick("PPUI_BTN_CLOSE25");
   else if(action == "CLOSE 50%") RtHandlePanelClick("PPUI_BTN_CLOSE50");
   else if(action == "CLOSE 75%") RtHandlePanelClick("PPUI_BTN_CLOSE75");
   else if(action == "CLOSE 100%") RtHandlePanelClick("PPUI_BTN_CLOSE100");
   else if(action == "CLOSE PROFIT") RtHandlePanelClick("PPUI_BTN_CLOSEWIN");
   else if(action == "CLOSE LOSS") RtHandlePanelClick("PPUI_BTN_CLOSELOSS");
   else if(action == "RISK FREE") RtHandlePanelClick("PPUI_BTN_RISKFREE");
   else if(action == "TRAIL STOP") RtHandlePanelClick("PPUI_BTN_TRAIL");
   else if(action == "PROFIT TRAIL") RtHandlePanelClick("PPUI_BTN_PTRAIL");
   else if(action == "AUTO CLOSE") RtHandlePanelClick("PPUI_BTN_APARTIAL");
   else if(action == "SCALP DRAG") RtHandlePanelClick("PPUI_BTN_SCALP");
}


#endif // ABF_RUNTIME_PANEL_MQH
