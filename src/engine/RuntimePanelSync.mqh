// ABF Expert - runtime panel button/text sync and theme application (FR-053, FR-058, FR-060).
#ifndef ABF_RUNTIME_PANEL_SYNC_MQH
#define ABF_RUNTIME_PANEL_SYNC_MQH

#include "RuntimeState.mqh"
#include "../core/Inputs.mqh"
#include "../core/Log.mqh"
#include "../core/State.mqh"
#include "../panel/PanelFrame.mqh"
#include "../panel/PanelControls.mqh"
#include "../panel/FreeScroll.mqh"
#include "../risk/ProfitLimit.mqh"
#include "../risk/DrawdownOverlay.mqh"
#include "../diag/Hotkeys.mqh"
#include "../diag/Sound.mqh"
#include "../objects/ObjectVisibility.mqh"
#include "../tools/ToolRegistry.mqh"
#include "RuntimeTools.mqh"
#include "../themes/Themes.mqh"
#include "../entry/LineSetup.mqh"

string RtLayoutText(const string name)
{
   for(int i = 0; i < ArraySize(g_rtPanelBase); i++)
      if(g_rtPanelBase[i].name == name)
         return g_rtPanelBase[i].text;
   return "";
}

string RtFormatNumber(const string defaultText, const double value)
{
   int dot = StringFind(defaultText, ".");
   int digits = dot >= 0 ? StringLen(defaultText) - dot - 1 : 0;
   if(digits <= 0)
   {
      if(MathAbs(value - MathRound(value)) < 0.0000001)
         return DoubleToString(value, 0);
      return DoubleToString(value, 2);
   }
   return DoubleToString(value, digits);
}

bool RtTimeframeButtonRole(const string name, int &role)
{
   role = 0;
   if(name == "PPUI_BTN_EMA" || name == "PPUI_BTN_FIBO" ||
      name == "PPUI_BTN_POC" || name == "PPUI_BTN_TLINES")
      return true;
   int slot = 0;
   if(StringFind(name, "PPUI_BTN_EMAH") == 0) slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
   else if(StringFind(name, "PPUI_BTN_FIBH") == 0) slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
   else if(StringFind(name, "PPUI_BTN_POCH") == 0) slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
   else if(StringFind(name, "PPUI_BTN_TLH") == 0) slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
   if(slot >= 1 && slot <= 4)
   {
      role = slot;
      return true;
   }
   return false;
}

void RtSetButtonStyle(const string name, const bool active)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      return;
   long col = active ? 0 : 12828350;
   long bg = active ? 7457838 : 4471351;
   int role = 0;
   if(active && RtTimeframeButtonRole(name, role))
   {
      col = (g_rtDarkTheme && role == 1) ? 0 : 16777215;
      bg = ThemeActiveTimeframeColor(role, g_rtDarkTheme);
   }
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, col);
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(chartId, name, OBJPROP_STATE, active ? 1 : 0);
}

void RtSetModeButtonStyle(const string name, const bool active, const long activeBg, const long activeColor)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      return;
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, active ? activeBg : 4471351);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, active ? activeColor : 12828350);
   ObjectSetInteger(chartId, name, OBJPROP_STATE, active ? 1 : 0);
}

bool RtTfLineButtonIndex(const string name, int &index)
{
   index = -1;
   if(StringFind(name, "PPUI_BTN_TF") != 0 || StringLen(name) != 12)
      return false;
   index = (int)StringGetCharacter(name, 11) - (int)'0';
   return index >= 0 && index < 5;
}

bool RtToolActive(const string name)
{
   string family = "";
   int slot = 0;
   if(RtMultiToolButtonInfo(name, family, slot))
   {
      ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
      bool valid = family == "tfc" ? ToolTfcSlotValid(chartTf, slot) : ToolSubSlotValid(chartTf, slot);
      return valid && RtSlotGet(family, slot);
   }
   int tfIndex = -1;
   if(RtTfLineButtonIndex(name, tfIndex))
      return g_rtTfLineOn[tfIndex];
   if(name == "PPUI_BTN_FVG") return ToolRegistryIsEnabled("fvg");
   if(name == "PPUI_BTN_IFVG") return ToolRegistryIsEnabled("ifvg");
   if(name == "PPUI_BTN_OB") return ToolRegistryIsEnabled("orderblock");
   if(name == "PPUI_BTN_ZONES") return ToolRegistryIsEnabled("supplydemand");
   if(name == "PPUI_BTN_RSIDIV") return ToolRegistryIsEnabled("rsidiv");
   if(name == "PPUI_BTN_CTIMER") return ToolRegistryIsEnabled("candletimer");
   if(name == "PPUI_BTN_NEWS") return ToolRegistryIsEnabled("news");
   if(name == "PPUI_BTN_ICHI") return ToolRegistryIsEnabled("ichimoku");
   if(name == "PPUI_BTN_LEVELS") return ToolRegistryIsEnabled("keylevels");
   if(name == "PPUI_BTN_SESSIONS") return ToolRegistryIsEnabled("sessions");
   if(name == "PPUI_BTN_BOS") return g_rtBosOn;
   if(name == "PPUI_BTN_CHOCH") return g_rtChochOn;
   if(name == "PPUI_BTN_SCALP") return g_rtScalpOn;
   return false;
}

void RtSyncSubButtonLabels()
{
   string labels[];
   ToolSubButtonLabels((ENUM_TIMEFRAMES)Period(), labels);
   PanelApplySubButtonLabels(g_rtPanelBase);
   long chartId = ChartID();
   string prefixes[5] = {"PPUI_BTN_TLH", "PPUI_BTN_EMAH", "PPUI_BTN_FIBH",
                         "PPUI_BTN_POCH", "PPUI_BTN_TFC"};
   for(int p = 0; p < 5; p++)
      for(int i = 0; i < 4; i++)
      {
         string name = prefixes[p] + IntegerToString(i);
         if(ObjectFind(chartId, name) >= 0)
            ObjectSetString(chartId, name, OBJPROP_TEXT, labels[i]);
      }
}

void RtSyncPanelButtons()
{
   long chartId = ChartID();
   if(ObjectFind(chartId, "PPUI_BTN_DIR") >= 0)
   {
      ObjectSetString(chartId, "PPUI_BTN_DIR", OBJPROP_TEXT, EntryDirText(g_rtMarketBuy));
      ObjectSetInteger(chartId, "PPUI_BTN_DIR", OBJPROP_COLOR, g_rtMarketBuy ? 0 : 16777215);
      ObjectSetInteger(chartId, "PPUI_BTN_DIR", OBJPROP_BGCOLOR, g_rtMarketBuy ? 7457838 : 3951847);
      ObjectSetInteger(chartId, "PPUI_BTN_DIR", OBJPROP_STATE, 0);
   }
   if(ObjectFind(chartId, "PPUI_BTN_TVDARK") >= 0)
      ObjectSetInteger(chartId, "PPUI_BTN_TVDARK", OBJPROP_BORDER_COLOR, g_rtDarkTheme ? 16777215 : 4997180);
   if(ObjectFind(chartId, "PPUI_BTN_TVLIGHT") >= 0)
      ObjectSetInteger(chartId, "PPUI_BTN_TVLIGHT", OBJPROP_BORDER_COLOR, g_rtDarkTheme ? 4997180 : 16777215);
   RtSetModeButtonStyle("PPUI_BTN_PBUY", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_PBUY, 7457838, 0);
   RtSetModeButtonStyle("PPUI_BTN_PSELL", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_PSELL, 3951847, 16777215);
   RtSetModeButtonStyle("PPUI_BTN_MARKET", g_rtSetup.active && g_rtSetup.mode == ABF_ENTRY_MARKET, 16750848, 16777215);
   RtSetButtonStyle("PPUI_BTN_LOT", g_rtSizeMode == ABF_SIZE_LOT);
   RtSetButtonStyle("PPUI_BTN_PCT", g_rtSizeMode == ABF_SIZE_PCT);
   RtSetButtonStyle("PPUI_BTN_USD", g_rtSizeMode == ABF_SIZE_USD);
   string toggleNames[] = {"PPUI_BTN_TRAIL", "PPUI_BTN_PTRAIL", "PPUI_BTN_APARTIAL", "PPUI_BTN_RISKGUARD", "PPUI_BTN_AUTOCLOSE"};
   bool toggleVals[] = {g_rtTrailOn, g_rtPtrailOn, g_rtAutoCloseOn, g_rtRiskGuardOn, g_rtAutoCloseDdOn};
   for(int i = 0; i < 5; i++)
      RtSetButtonStyle(toggleNames[i], toggleVals[i]);
   RtSetButtonStyle("PPUI_BTN_PLIMIT", g_rtProfitLimitOn);
   RtSetButtonStyle("PPUI_BTN_KEYS", g_rtKeysOn);
   RtSetButtonStyle("PPUI_BTN_SHOT", g_rtShotOn);
   RtSetButtonStyle("PPUI_BTN_SOUND", g_rtSoundOn);
   RtSetButtonStyle("PPUI_BTN_FREE", g_rtFreeScrollOn);
   string toolButtons[] = {"PPUI_BTN_TLINES", "PPUI_BTN_TLH0", "PPUI_BTN_TLH1", "PPUI_BTN_TLH2", "PPUI_BTN_TLH3",
                           "PPUI_BTN_EMA", "PPUI_BTN_EMAH0", "PPUI_BTN_EMAH1", "PPUI_BTN_EMAH2", "PPUI_BTN_EMAH3",
                           "PPUI_BTN_FIBO", "PPUI_BTN_FIBH0", "PPUI_BTN_FIBH1", "PPUI_BTN_FIBH2", "PPUI_BTN_FIBH3",
                           "PPUI_BTN_POC", "PPUI_BTN_POCH0", "PPUI_BTN_POCH1", "PPUI_BTN_POCH2", "PPUI_BTN_POCH3",
                           "PPUI_BTN_TFC0", "PPUI_BTN_TFC1", "PPUI_BTN_TFC2", "PPUI_BTN_TFC3",
                           "PPUI_BTN_FVG", "PPUI_BTN_IFVG", "PPUI_BTN_BOS", "PPUI_BTN_CHOCH", "PPUI_BTN_OB",
                           "PPUI_BTN_ZONES", "PPUI_BTN_RSIDIV", "PPUI_BTN_CTIMER", "PPUI_BTN_NEWS",
                           "PPUI_BTN_ICHI", "PPUI_BTN_LEVELS", "PPUI_BTN_SESSIONS", "PPUI_BTN_SCALP"};
   for(int i = 0; i < ArraySize(toolButtons); i++)
      RtSetButtonStyle(toolButtons[i], RtToolActive(toolButtons[i]));
   for(int i = 0; i < 5; i++)
      RtSetButtonStyle("PPUI_BTN_TF" + IntegerToString(i), g_rtTfLineOn[i]);
   if(ObjectFind(chartId, "ABF_OBJ_BTN") >= 0)
   {
      ObjectSetInteger(chartId, "ABF_OBJ_BTN", OBJPROP_BGCOLOR, ObjectVisibilityButtonColor(g_rtObjectsVisible));
      ObjectSetInteger(chartId, "ABF_OBJ_BTN", OBJPROP_COLOR, g_rtObjectsVisible ? 12828350 : 0);
      ObjectSetInteger(chartId, "ABF_OBJ_BTN", OBJPROP_STATE, g_rtObjectsVisible ? 0 : 1);
   }
   if(ObjectFind(chartId, "ABF_TOGGLE_BTN") >= 0)
   {
      ObjectSetInteger(chartId, "ABF_TOGGLE_BTN", OBJPROP_BGCOLOR, 7457838);
      ObjectSetInteger(chartId, "ABF_TOGGLE_BTN", OBJPROP_COLOR, 0);
      ObjectSetInteger(chartId, "ABF_TOGGLE_BTN", OBJPROP_STATE, 1);
   }
   if(ObjectFind(chartId, "ABF_TELEGRAM_TAG") >= 0)
      ObjectSetInteger(chartId, "ABF_TELEGRAM_TAG", OBJPROP_COLOR, g_rtDarkTheme ? 10195084 : 6905434);
}

void RtSyncLockIndicators()
{
   long chartId = ChartID();
   if(ObjectFind(chartId, "PPUI_BTN_PLIMIT") < 0)
      return;
   bool locked = ProfitLimitLocked(_Symbol, RtAccount());
   ObjectSetString(chartId, "PPUI_BTN_PLIMIT", OBJPROP_TEXT, locked ? "LOCKED" : "PROFIT LIMIT");
   ObjectSetInteger(chartId, "PPUI_BTN_PLIMIT", OBJPROP_STATE, (locked || g_rtProfitLimitOn) ? 1 : 0);
   ObjectSetInteger(chartId, "PPUI_BTN_PLIMIT", OBJPROP_BGCOLOR, g_rtProfitLimitOn ? 7457838 : 4471351);
   ObjectSetInteger(chartId, "PPUI_BTN_PLIMIT", OBJPROP_COLOR, g_rtProfitLimitOn ? 0 : 12828350);
}

void RtApplyTheme(const bool dark)
{
   g_rtDarkTheme = dark;
   ThemeApplyChart(ChartID(), dark);
   RtToolEngineRefreshAll(ChartID());
   RtSyncPanelButtons();
   ChartRedraw(ChartID());
}

// R-31 bounded: InpFontScalePct 5/50/150 showed no panel font/geometry change on the 1920x1080 host.
void PanelApplyFontScale(const long chartId, const int scalePct)
{
   if(scalePct == 0 || chartId == 0)
      return;
   // shortcut: no host-visible scaling law observed beyond tested auto(0); upgrade when scaling evidence exists.
}

#endif // ABF_RUNTIME_PANEL_SYNC_MQH
