// ABF Expert - clean-room MQL5 clone integration entry (release target 1.0.0).
// Thin lifecycle entry: modules are wired through src/engine/Runtime.mqh.
// Release qualification evidence remains pending: docs/verification/release-candidate-1.0.0.md.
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
#include "entry/SetupStyle.mqh"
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
#include "engine/ToolEngine.mqh"
#include "engine/Runtime.mqh"

int OnInit()
{
   RtRuntimeInit();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   RtRuntimeDeinit();
}

void OnTick()
{
   RtRuntimeTick();
}

void OnTimer()
{
   RtRuntimeTimer();
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   RtRuntimeChartEvent(id, lparam, dparam, sparam);
}

void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request,
                        const MqlTradeResult &result)
{
   RtHandleTradeTransaction(trans);
}
