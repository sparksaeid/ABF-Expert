// ABF Expert - clean-room MQL5 clone integration entry (release target 1.0.0).
// Integrates the phase-0..4 contract modules; runtime parity/qualification evidence is tracked in
// docs/verification/release-candidate-1.0.0.md before any 1.0.0 release tag.
#property description "ABF Expert clean-room clone (contract integration candidate; release qualification pending)"

#include "core/Inputs.mqh"
#include "core/State.mqh"
#include "core/MoneyMath.mqh"
#include "core/TimeMath.mqh"
#include "core/Log.mqh"
#include "panel/PanelLayout.mqh"
#include "panel/PanelControls.mqh"
#include "panel/PanelSections.mqh"
#include "panel/PanelFrame.mqh"
#include "panel/FreeScroll.mqh"
#include "entry/Sizing.mqh"
#include "entry/InputBoxes.mqh"
#include "entry/RiskWarning.mqh"
#include "entry/OrderMeta.mqh"
#include "entry/LineSetup.mqh"
#include "entry/EntryModes.mqh"
#include "entry/OrderGateway.mqh"
#include "entry/RrControls.mqh"
#include "entry/ScalpDrag.mqh"
#include "exit/PartialClose.mqh"
#include "exit/SelectiveClose.mqh"
#include "exit/RiskFree.mqh"
#include "exit/Trailing.mqh"
#include "exit/AutoClose.mqh"
#include "risk/DrawdownOverlay.mqh"
#include "risk/ProfitLimit.mqh"
#include "risk/RiskGuard.mqh"
#include "risk/AutoCloseDD.mqh"
#include "risk/RiskLocks.mqh"
#include "risk/DdLimits.mqh"
#include "tools/ToolBase.mqh"
#include "tools/ToolNaming.mqh"
#include "tools/ToolRegistry.mqh"
#include "tools/TrendlineFit.mqh"
#include "tools/Trendlines.mqh"
#include "tools/Ema.mqh"
#include "tools/FibonacciLevels.mqh"
#include "tools/Fibonacci.mqh"
#include "tools/PocBins.mqh"
#include "tools/Poc.mqh"
#include "tools/HigherTfCandles.mqh"
#include "tools/Fvg.mqh"
#include "tools/FvgScore.mqh"
#include "tools/Ifvg.mqh"
#include "tools/StructureMath.mqh"
#include "tools/Structure.mqh"
#include "tools/OrderBlock.mqh"
#include "tools/OrderBlockScore.mqh"
#include "tools/SupplyDemandMath.mqh"
#include "tools/SupplyDemand.mqh"
#include "tools/RsiMath.mqh"
#include "tools/RsiDivergence.mqh"
#include "tools/CandleTimer.mqh"
#include "tools/KeyLevelsData.mqh"
#include "tools/KeyLevels.mqh"
#include "tools/Sessions.mqh"
#include "tools/IchimokuMath.mqh"
#include "tools/Ichimoku.mqh"
#include "themes/Themes.mqh"
#include "news/FfNews.mqh"
#include "shots/ScreenshotJournal.mqh"
#include "objects/ObjectVisibility.mqh"
#include "diag/Hotkeys.mqh"
#include "diag/Sound.mqh"

PanelObject g_panelBase[];
PanelState g_panelState;
EntrySetup g_setup;
RrControlsState g_rrState;
bool g_objectsVisible = true;
bool g_darkTheme = false;
bool g_keysOn = false;

int OnInit()
{
   LineSetupClear(g_setup);
   RrControlsReset(g_rrState);
   ToolRegistryInitBuiltins();
   BuildPanelLayout(g_panelBase);
   PanelLoadState(_Symbol, AccountInfoInteger(ACCOUNT_LOGIN), InpMagic, g_panelState);
   PanelRender(ChartID(), g_panelBase, g_panelState);
   EventSetTimer(1);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   PanelSaveState(_Symbol, AccountInfoInteger(ACCOUNT_LOGIN), g_panelState);
}

void OnTick()
{
   // Runtime engine wiring is deferred until golden fixture parity is executable (release gate).
}

void OnTimer()
{
   // Per-second overlays (candle timer/session countdown) are contract helpers in this candidate.
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id != CHARTEVENT_OBJECT_CLICK)
      return;
   if(sparam == "ABF_TOGGLE_BTN")
   {
      PanelToggleHidden(ChartID(), g_panelBase, g_panelState);
   }
   else if(sparam == "ABF_OBJ_BTN")
   {
      g_objectsVisible = !g_objectsVisible;
      ObjectVisibilitySetAll(ChartID(), g_objectsVisible);
   }
   else if(sparam == "PPUI_BTN_ZM")
   {
      PanelZoomStep(g_panelState, -1);
      PanelRender(ChartID(), g_panelBase, g_panelState);
   }
   else if(sparam == "PPUI_BTN_ZP")
   {
      PanelZoomStep(g_panelState, 1);
      PanelRender(ChartID(), g_panelBase, g_panelState);
   }
   else if(sparam == "PPUI_BTN_TVDARK")
   {
      g_darkTheme = true;
      ThemeApplyChart(ChartID(), true);
   }
   else if(sparam == "PPUI_BTN_TVLIGHT")
   {
      g_darkTheme = false;
      ThemeApplyChart(ChartID(), false);
   }
   else if(sparam == "PPUI_BTN_SOUND")
   {
      bool enabled = SoundToggleEnabled(_Symbol, AccountInfoInteger(ACCOUNT_LOGIN));
      SoundSetEnabled(_Symbol, AccountInfoInteger(ACCOUNT_LOGIN), !enabled);
   }
   else if(sparam == "PPUI_BTN_KEYS")
   {
      g_keysOn = !g_keysOn;
      PanelSetButtonActiveColor(ChartID(), "PPUI_BTN_KEYS", g_keysOn);
   }
}
