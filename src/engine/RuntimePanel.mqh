// ABF Expert - runtime panel/hotkey action router.
#ifndef ABF_RUNTIME_PANEL_MQH
#define ABF_RUNTIME_PANEL_MQH

#include "RuntimeState.mqh"
#include "ToolEngine.mqh"
#include "RuntimeControls.mqh"
#include "RuntimeSetupUi.mqh"
#include "RuntimePersist.mqh"
#include "RuntimeTradeUi.mqh"
#include "../entry/RiskWarning.mqh"

void RtHandleToolButton(const string name)
{
   if(RtHandleEmaChipClick(name))
      return;
   int tfIndex = -1;
   if(RtTfLineButtonIndex(name, tfIndex))
   {
      g_rtTfLineOn[tfIndex] = !g_rtTfLineOn[tfIndex];
      PanelSetButtonActiveColor(ChartID(), name, g_rtTfLineOn[tfIndex]);
      RtTfLinesSetEnabled(tfIndex, g_rtTfLineOn[tfIndex]);
      return;
   }
   string multiFamily = "";
   int multiSlot = 0;
   if(RtMultiToolButtonInfo(name, multiFamily, multiSlot))
   {
      RtToggleMultiToolButton(name);
      return;
   }
   string toolId = "";
   if(name == "PPUI_BTN_TLINES") toolId = "trendlines";
   else if(name == "PPUI_BTN_EMA") toolId = "ema";
   else if(name == "PPUI_BTN_FIBO") toolId = "fibonacci";
   else if(name == "PPUI_BTN_POC") toolId = "poc";
   else if(name == "PPUI_BTN_TFC0" || name == "PPUI_BTN_TFC1" ||
           name == "PPUI_BTN_TFC2" || name == "PPUI_BTN_TFC3") toolId = "tfc";
   else if(name == "PPUI_BTN_FVG") toolId = "fvg";
   else if(name == "PPUI_BTN_IFVG") toolId = "ifvg";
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
      if(ObjectFind(ChartID(), name) >= 0)
         ObjectSetInteger(ChartID(), name, OBJPROP_BGCOLOR, ObjectVisibilityButtonColor(g_rtObjectsVisible));
      return;
   }
   if(name == "PPUI_BTN_ZM") { PanelZoomStep(g_rtPanelState, 1); PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_BTN_ZP") { PanelZoomStep(g_rtPanelState, -1); PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(StringFind(name, "PPUI_SECB_") == 0 || StringFind(name, "PPUI_SEC_") == 0)
   {
      int section = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0';
      PanelToggleSection(ChartID(), g_rtPanelBase, g_rtPanelState, section);
      return;
   }
   if(name == "PPUI_SECX_OPEN") { PanelExpandAll(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_SECX_CLOSE") { PanelCollapseAll(ChartID(), g_rtPanelBase, g_rtPanelState); return; }
   if(name == "PPUI_BTN_BOS" || name == "PPUI_BTN_CHOCH")
   {
      bool isBos = name == "PPUI_BTN_BOS";
      if(isBos) g_rtBosOn = !g_rtBosOn; else g_rtChochOn = !g_rtChochOn;
      PanelSetButtonActiveColor(ChartID(), name, isBos ? g_rtBosOn : g_rtChochOn);
      RtToolDrawStructure(ChartID());
      return;
   }
   if(name == "PPUI_BTN_SCALP")
   {
      g_rtScalpOn = !g_rtScalpOn;
      PanelSetButtonActiveColor(ChartID(), name, g_rtScalpOn);
      if(!g_rtScalpOn)
         RtScalpCancelDrag();
      return;
   }
   if(name == "PP_RRLOCK" || StringFind(name, "PP_RR_") == 0)
   {
      RtHandleSetupRrButton(name);
      return;
   }
   if(name == "PP_PFLOCK")
   {
      g_rtPriceLockOn = !g_rtPriceLockOn;
      RtSetupRender();
      return;
   }
   if(StringFind(name, "PPUI_STP_") == 0)
   {
      RtHandleStepper(name);
      return;
   }
   if(name == "PPUI_BTN_LOT") { RtSizeModeButton(ABF_SIZE_LOT); return; }
   if(name == "PPUI_BTN_PCT") { RtSizeModeButton(ABF_SIZE_PCT); return; }
   if(name == "PPUI_BTN_USD") { RtSizeModeButton(ABF_SIZE_USD); return; }
   if(name == "PPUI_BTN_PBUY" || name == "PPUI_BTN_PSELL")
   {
      bool buy = name == "PPUI_BTN_PBUY";
      double live = RtLivePrice(buy);
      double slPts = RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL);
      double tpPts = RtBoxPoints("PPUI_EDIT_TP", InpDefaultTP);
      LineSetupTogglePending(buy, live, slPts, tpPts, RtPoint(), InpPendingOffset, g_rtSetup);
      if(g_rtSetup.active && g_rtRrState.locked)
         RrControlsApplyLockedToNewSetup(g_rtSetup, live, g_rtRrState);
      g_rtQuickRrActive = 0;
      RtSetupRender();
      return;
   }
   if(name == "PPUI_BTN_MARKET")
   {
      double live = RtLivePrice(g_rtMarketBuy);
      EntryMarketToggle(g_rtMarketBuy, live, RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL),
                        RtBoxPoints("PPUI_EDIT_TP", InpDefaultTP), RtPoint(), g_rtSetup);
      if(g_rtSetup.active && g_rtRrState.locked)
         RrControlsApplyLockedToNewSetup(g_rtSetup, live, g_rtRrState);
      g_rtQuickRrActive = 0;
      RtSetupRender();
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
      RtScalpSyncPendingLines();
      RtTradeSyncLabels();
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
      double slPointsActual = MathAbs(price - g_rtSetup.sl) / RtPoint();
      double riskUsd = lots * slPointsActual * valuePerPoint;
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      double riskPct = balance > 0.0 ? riskUsd / balance * 100.0 : 0.0;
      if(!RiskWarningConfirm(riskPct, riskUsd, InpRiskWarnPct))
         return;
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
      RtApplyTheme(name == "PPUI_BTN_TVDARK");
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
      bool wasEnabled = ToolRegistryIsEnabled("news");
      int state = ToolRegistryOnButtonClick(ChartID(), "news");
      if(state != 1)
      {
         g_rtNewsRetryPending = false;
         g_rtNewsLastFetch = 0;
      }
      else if(!wasEnabled)
      {
         RtFetchAndPlotNews();
      }
      PanelSetButtonActiveColor(ChartID(), name, state == 1);
      return;
   }
   RtHandleToolButton(name);
}

void RtHandleHotkeyAction(const string key)
{
   string action = HotkeyActionForKeyConfig(key, InpHotkeys);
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
