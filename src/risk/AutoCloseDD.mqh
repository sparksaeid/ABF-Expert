// ABF Expert - AUTO-CLOSE DD trigger, lock and release (FR-032).
#ifndef ABF_AUTO_CLOSE_DD_MQH
#define ABF_AUTO_CLOSE_DD_MQH

#include "../core/Log.mqh"
#include "../core/State.mqh"
#include "../entry/OrderGateway.mqh"

bool AutoCloseDdShouldTrigger(const double dailyDdPct, const double limitPct, const bool locked)
{
   return !locked && dailyDdPct <= -MathAbs(limitPct);
}

bool AutoCloseDdShouldRelease(const double dailyDdPct, const double limitPct)
{
   return dailyDdPct > -MathAbs(limitPct);
}

bool AutoCloseDdLocked(const string symbol, const long account)
{
   return StateGetBool(StatePanelKey(symbol, account, "ddlock"), false);
}

void AutoCloseDdEvaluate(const string symbol, const long account, const long magic, const double dailyDdPct,
                         const double limitPct)
{
   bool locked = AutoCloseDdLocked(symbol, account);
   double lossPct = MathAbs(dailyDdPct);
   if(AutoCloseDdShouldTrigger(dailyDdPct, limitPct, locked))
   {
      OrderGatewayCloseAllOwned(symbol, magic);
      StateSetBool(StatePanelKey(symbol, account, "ddlock"), true);
      Print(LogAutoCloseDdTriggered(lossPct, limitPct));
      LogEmitAlertAndJournal(LogAutoCloseDdAlert(lossPct));
   }
   else if(locked && AutoCloseDdShouldRelease(dailyDdPct, limitPct))
   {
      StateSetBool(StatePanelKey(symbol, account, "ddlock"), false);
      Print(LogAutoCloseDdReleased(lossPct, limitPct));
   }
}

#endif // ABF_AUTO_CLOSE_DD_MQH
