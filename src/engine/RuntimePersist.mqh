// ABF Expert - runtime panel field/tool state persistence (FR-006, FR-028, FR-034, FR-058).
#ifndef ABF_RUNTIME_PERSIST_MQH
#define ABF_RUNTIME_PERSIST_MQH

#include "RuntimeState.mqh"
#include "RuntimePanelSync.mqh"
#include "RuntimeTools.mqh"
#include "../core/State.mqh"
#include "../entry/Sizing.mqh"
#include "../entry/EntryModes.mqh"
#include "../diag/Hotkeys.mqh"
#include "../diag/Sound.mqh"
#include "../tools/ToolRegistry.mqh"

double RtBoxState(const string objectName, const string key)
{
   string rawDefault = RtLayoutText(objectName);
   double fallback = SizingIsNumericText(rawDefault) ? StringToDouble(rawDefault) : 0.0;
   return StateGetDouble(RtKey(key), fallback);
}

void RtSetTextIfPresent(const string name, const string text)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) >= 0)
      ObjectSetString(chartId, name, OBJPROP_TEXT, text);
}

void RtSyncPanelTexts()
{
   long chartId = ChartID();
   long account = RtAccount();
   string sizeKey = g_rtSizeMode == ABF_SIZE_PCT ? "size_pct" :
                    (g_rtSizeMode == ABF_SIZE_USD ? "size_usd" : "size_lot");
   double sizeFallback = g_rtSizeMode == ABF_SIZE_PCT ? InpDefaultRiskPct :
                         (g_rtSizeMode == ABF_SIZE_USD ? InpDefaultRiskUSD : InpDefaultLot);
   RtSetTextIfPresent("PPUI_EDIT_SIZE", DoubleToString(StateGetDouble(RtKey(sizeKey), sizeFallback), 2));
   RtSetTextIfPresent("PPUI_EDIT_SL", RtFormatNumber(RtLayoutText("PPUI_EDIT_SL"), RtBoxState("PPUI_EDIT_SL", "sl")));
   RtSetTextIfPresent("PPUI_EDIT_TP", RtFormatNumber(RtLayoutText("PPUI_EDIT_TP"), RtBoxState("PPUI_EDIT_TP", "tp")));
   RtSetTextIfPresent("PPUI_EDIT_QR", RtFormatNumber(RtLayoutText("PPUI_EDIT_QR"), RtBoxState("PPUI_EDIT_QR", "qr")));
   RtSetTextIfPresent("PPUI_EDIT_TRAIL", RtFormatNumber(RtLayoutText("PPUI_EDIT_TRAIL"), RtBoxState("PPUI_EDIT_TRAIL", "trail")));
   RtSetTextIfPresent("PPUI_EDIT_PTRAIL", RtFormatNumber(RtLayoutText("PPUI_EDIT_PTRAIL"), RtBoxState("PPUI_EDIT_PTRAIL", "ptrail")));
   RtSetTextIfPresent("PPUI_EDIT_APARTIAL", RtFormatNumber(RtLayoutText("PPUI_EDIT_APARTIAL"), RtBoxState("PPUI_EDIT_APARTIAL", "appct")));
   RtSetTextIfPresent("PPUI_EDIT_AUTOCLOSE", RtFormatNumber(RtLayoutText("PPUI_EDIT_AUTOCLOSE"), RtBoxState("PPUI_EDIT_AUTOCLOSE", "acpct")));
   RtSetTextIfPresent("PPUI_EDIT_PLIMIT", RtFormatNumber(RtLayoutText("PPUI_EDIT_PLIMIT"), RtBoxState("PPUI_EDIT_PLIMIT", "plpct")));
   RtSetTextIfPresent("PPUI_EDIT_RISKPCT", RtFormatNumber(RtLayoutText("PPUI_EDIT_RISKPCT"), RtBoxState("PPUI_EDIT_RISKPCT", "riskpct")));
   RtSetTextIfPresent("PPUI_EDIT_DD_DAILY", RtFormatNumber(RtLayoutText("PPUI_EDIT_DD_DAILY"), RtBoxState("PPUI_EDIT_DD_DAILY", "ddd")));
   RtSetTextIfPresent("PPUI_EDIT_DD_MAX", RtFormatNumber(RtLayoutText("PPUI_EDIT_DD_MAX"), RtBoxState("PPUI_EDIT_DD_MAX", "ddm")));
   string initKey = StateAccountInitBalanceKey(account, InpMagic);
   double initFallback = InpInitialBalance > 0.0 ? InpInitialBalance : AccountInfoDouble(ACCOUNT_BALANCE);
   RtSetTextIfPresent("PPUI_EDIT_INITBAL", DoubleToString(StateGetDouble(initKey, initFallback), 2));
   RtSetTextIfPresent("PPUI_BTN_DIR", EntryDirText(g_rtMarketBuy));
   RtSyncSubButtonLabels();
   if(ObjectFind(chartId, "PPUI_BTN_KEYS") >= 0)
      ObjectSetString(chartId, "PPUI_BTN_KEYS", OBJPROP_TOOLTIP, HotkeyKeysTooltip(g_rtKeysOn));
}

void RtRenderPanel()
{
   PanelRender(ChartID(), g_rtPanelBase, g_rtPanelState);
   RtSyncPanelTexts();
   RtSyncPanelButtons();
   RtSyncLockIndicators();
}

string RtToolStateKey(const string id)
{
   if(id == "trendlines") return "tlon";
   if(id == "ema") return "emaon";
   if(id == "fibonacci") return "fibon";
   if(id == "poc") return "pocon";
   if(id == "fvg") return "fvg";
   if(id == "ifvg") return "ifvg";
   if(id == "orderblock") return "ob";
   if(id == "supplydemand") return "zones";
   if(id == "rsidiv") return "rsidiv";
   if(id == "candletimer") return "ctimer";
   if(id == "sessions") return "sessions";
   if(id == "ichimoku") return "ichi";
   if(id == "news") return "news";
   if(id == "keylevels") return "levels";
   return "";
}

void RtLoadRuntimeState()
{
   long account = RtAccount();
   g_rtSizeMode = (int)StateGetLong(RtKey("sizemode"), ABF_SIZE_LOT);
   if(g_rtSizeMode < ABF_SIZE_LOT || g_rtSizeMode > ABF_SIZE_USD)
      g_rtSizeMode = ABF_SIZE_LOT;
   g_rtMarketBuy = StateGetBool(RtKey("marketbuy"), false);
   g_rtProfitLimitOn = StateGetBool(RtKey("plon"), false);
   g_rtRiskGuardOn = StateGetBool(RtKey("riskguard"), false);
   g_rtAutoCloseDdOn = StateGetBool(RtKey("autoclose"), false);
   g_rtAutoCloseOn = StateGetBool(RtKey("apon"), false);
   g_rtTrailOn = StateGetBool(RtKey("trailon"), false);
   g_rtPtrailOn = StateGetBool(RtKey("ptrailon"), false);
   g_rtKeysOn = StateGetBool(RtKey("keyson"), StateGetBool(RtKey("keys"), InpKeysDefaultOn));
   g_rtShotOn = StateGetBool(RtKey("shoton"), false);
   g_rtSoundOn = SoundToggleEnabled(_Symbol, account);
   g_rtFreeScrollOn = StateGetBool(RtKey("freescroll"), false);
   g_rtScalpOn = StateGetBool(RtKey("scalp"), false);
   g_rtBosOn = StateGetBool(RtKey("bos"), false);
   g_rtChochOn = StateGetBool(RtKey("choch"), false);
   g_rtRrState.locked = StateGetBool(RtKey("rrlock"), false);
   g_rtRrState.lockedRr = StateGetDouble(RtKey("rrlockval"), 0.0);
   if(g_rtRrState.lockedRr <= 0.0)
      g_rtRrState.locked = false;
   for(int i = 0; i < ArraySize(g_toolIds); i++)
   {
      string key = RtToolStateKey(g_toolIds[i]);
      if(key != "")
         g_toolEnabled[i] = StateGetBool(RtKey(key), false);
   }
   RtLoadToolSlots();
   bool tfDefaults[5] = {true, true, false, false, false};
   for(int s = 0; s < 5; s++)
      g_rtTfLineOn[s] = StateGetBool(RtKey("tfl" + IntegerToString(s)), tfDefaults[s]);
   string initKey = StateAccountInitBalanceKey(account, InpMagic);
   if(!GlobalVariableCheck(initKey))
      StateSetDouble(initKey, InpInitialBalance > 0.0 ? InpInitialBalance : AccountInfoDouble(ACCOUNT_BALANCE));
}

void RtStoreBox(const string objectName, const string key)
{
   if(ObjectFind(ChartID(), objectName) < 0)
      return;
   string raw = ObjectGetString(ChartID(), objectName, OBJPROP_TEXT);
   if(!SizingIsNumericText(raw))
      return;
   StateSetDouble(RtKey(key), StringToDouble(raw));
}

void RtSaveRuntimeState()
{
   long account = RtAccount();
   StateSetLong(RtKey("sizemode"), g_rtSizeMode);
   string sizeKey = g_rtSizeMode == ABF_SIZE_PCT ? "size_pct" :
                    (g_rtSizeMode == ABF_SIZE_USD ? "size_usd" : "size_lot");
   RtStoreBox("PPUI_EDIT_SIZE", sizeKey);
   RtStoreBox("PPUI_EDIT_SIZE", "size");
   RtStoreBox("PPUI_EDIT_SL", "sl");
   RtStoreBox("PPUI_EDIT_TP", "tp");
   RtStoreBox("PPUI_EDIT_QR", "qr");
   RtStoreBox("PPUI_EDIT_TRAIL", "trail");
   RtStoreBox("PPUI_EDIT_PTRAIL", "ptrail");
   RtStoreBox("PPUI_EDIT_APARTIAL", "appct");
   RtStoreBox("PPUI_EDIT_AUTOCLOSE", "acpct");
   RtStoreBox("PPUI_EDIT_PLIMIT", "plpct");
   RtStoreBox("PPUI_EDIT_RISKPCT", "riskpct");
   RtStoreBox("PPUI_EDIT_DD_DAILY", "ddd");
   RtStoreBox("PPUI_EDIT_DD_MAX", "ddm");
   if(ObjectFind(ChartID(), "PPUI_EDIT_INITBAL") >= 0)
   {
      string rawInit = ObjectGetString(ChartID(), "PPUI_EDIT_INITBAL", OBJPROP_TEXT);
      if(SizingIsNumericText(rawInit) && StringToDouble(rawInit) > 0.0)
         StateSetDouble(StateAccountInitBalanceKey(account, InpMagic), StringToDouble(rawInit));
   }
   StateSetBool(RtKey("marketbuy"), g_rtMarketBuy);
   StateSetBool(RtKey("plon"), g_rtProfitLimitOn);
   StateSetBool(RtKey("riskguard"), g_rtRiskGuardOn);
   StateSetBool(RtKey("autoclose"), g_rtAutoCloseDdOn);
   StateSetBool(RtKey("apon"), g_rtAutoCloseOn);
   StateSetBool(RtKey("trailon"), g_rtTrailOn);
   StateSetBool(RtKey("ptrailon"), g_rtPtrailOn);
   StateSetBool(RtKey("keyson"), g_rtKeysOn);
   StateSetBool(RtKey("shoton"), g_rtShotOn);
   StateSetBool(RtKey("sound"), g_rtSoundOn);
   StateSetBool(RtKey("freescroll"), g_rtFreeScrollOn);
   StateSetBool(RtKey("scalp"), g_rtScalpOn);
   StateSetBool(RtKey("bos"), g_rtBosOn);
   StateSetBool(RtKey("choch"), g_rtChochOn);
   StateSetBool(RtKey("rrlock"), g_rtRrState.locked);
   StateSetDouble(RtKey("rrlockval"), g_rtRrState.lockedRr);
   for(int i = 0; i < ArraySize(g_toolIds); i++)
   {
      string key = RtToolStateKey(g_toolIds[i]);
      if(key != "")
         StateSetBool(RtKey(key), g_toolEnabled[i]);
   }
   RtSaveToolSlots();
   for(int s = 0; s < 5; s++)
      StateSetBool(RtKey("tfl" + IntegerToString(s)), g_rtTfLineOn[s]);
}

void RtSizeModeButton(const int mode)
{
   if(mode == g_rtSizeMode)
   {
      RtSyncPanelButtons();
      return;
   }
   string oldKey = g_rtSizeMode == ABF_SIZE_PCT ? "size_pct" :
                   (g_rtSizeMode == ABF_SIZE_USD ? "size_usd" : "size_lot");
   RtStoreBox("PPUI_EDIT_SIZE", oldKey);
   g_rtSizeMode = mode;
   string newKey = mode == ABF_SIZE_PCT ? "size_pct" : (mode == ABF_SIZE_USD ? "size_usd" : "size_lot");
   double fallback = mode == ABF_SIZE_PCT ? InpDefaultRiskPct :
                     (mode == ABF_SIZE_USD ? InpDefaultRiskUSD : InpDefaultLot);
   RtSetTextIfPresent("PPUI_EDIT_SIZE", DoubleToString(StateGetDouble(RtKey(newKey), fallback), 2));
   RtSyncPanelButtons();
   RtSaveRuntimeState();
}

#endif // ABF_RUNTIME_PERSIST_MQH
