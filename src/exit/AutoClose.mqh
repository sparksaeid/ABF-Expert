// ABF Expert - AUTO CLOSE R-level partials, stop levels and percent persistence (FR-027, FR-028).
#ifndef ABF_AUTO_CLOSE_MQH
#define ABF_AUTO_CLOSE_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"
#include "../core/Log.mqh"
#include "../core/State.mqh"
#include "../entry/OrderGateway.mqh"

double AutoCloseBreakEven(const bool isBuy, const double entry, const double spreadPrice)
{
   return isBuy ? entry + spreadPrice : entry - spreadPrice;
}

// First trigger moves stop to break-even; triggerLevel 2 -> 1R, 3 -> 2R, ...
double AutoCloseStopForTrigger(const bool isBuy, const double be, const double initialSl, const int triggerLevel)
{
   if(triggerLevel <= 1)
      return be;
   return be + (triggerLevel - 1) * (be - initialSl);
}

string AutoCloseStopLabel(const int triggerLevel)
{
   if(triggerLevel <= 1)
      return "break-even";
   return IntegerToString(triggerLevel - 1) + "R";
}

double AutoCloseLevelVolume(const double currentVolume, const double percent, const double volumeStep)
{
   return PartialCloseVolume(currentVolume, percent, volumeStep);
}

double AutoCloseLoadPercent(const string symbol, const long account)
{
   return StateGetDouble(StatePanelKey(symbol, account, "appct"), InpAutoPartialPct);
}

void AutoCloseSavePercent(const string symbol, const long account, const double percent)
{
   StateSetDouble(StatePanelKey(symbol, account, "appct"), percent);
}

string AutoClosePartialLog(const double percent, const double volume, const ulong ticket)
{
   return LogAutoClosePartialClosed(percent, 1, volume, ticket);
}

string AutoCloseStopLog(const ulong ticket, const double stopPrice, const int triggerLevel)
{
   return LogAutoCloseStopMoved(ticket, stopPrice, AutoCloseStopLabel(triggerLevel));
}

#endif // ABF_AUTO_CLOSE_MQH
