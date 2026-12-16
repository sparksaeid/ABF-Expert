// ABF Expert - PROFIT LIMIT latch, close-all, alerts and release (FR-030).
#ifndef ABF_PROFIT_LIMIT_MQH
#define ABF_PROFIT_LIMIT_MQH

#include "../core/Inputs.mqh"
#include "../core/Log.mqh"
#include "../core/State.mqh"
#include "../entry/OrderGateway.mqh"

bool ProfitLimitShouldTrigger(const double dailyProfitPct, const double limitPct, const bool locked)
{
   return !locked && dailyProfitPct >= limitPct;
}

bool ProfitLimitShouldRelease(const double dailyProfitPct, const double limitPct)
{
   return dailyProfitPct < limitPct;
}

bool ProfitLimitLocked(const string symbol, const long account)
{
   return StateGetBool(StatePanelKey(symbol, account, "plock"), false);
}

void ProfitLimitEvaluate(const string symbol, const long account, const long magic, const double dailyProfitPct,
                         const double limitPct)
{
   bool locked = ProfitLimitLocked(symbol, account);
   if(ProfitLimitShouldTrigger(dailyProfitPct, limitPct, locked))
   {
      OrderGatewayCloseAllOwned(symbol, magic);
      StateSetBool(StatePanelKey(symbol, account, "plock"), true);
      string trigger = LogProfitLimitTriggered(dailyProfitPct, limitPct);
      Print(trigger);
      LogEmitAlertAndJournal(LogProfitLimitAlert(dailyProfitPct));
   }
   else if(locked && ProfitLimitShouldRelease(dailyProfitPct, limitPct))
   {
      StateSetBool(StatePanelKey(symbol, account, "plock"), false);
      Print(LogProfitLimitReleased(limitPct));
   }
}

#endif // ABF_PROFIT_LIMIT_MQH
