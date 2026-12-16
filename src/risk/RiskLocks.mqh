// ABF Expert - locked-state entry refusal templates and checks (FR-033).
#ifndef ABF_RISK_LOCKS_MQH
#define ABF_RISK_LOCKS_MQH

#include "../core/Log.mqh"

string RiskLocksBlockMessage(const bool profitLocked, const bool ddLocked, const double profitLimitPct,
                             const double autoClosePct)
{
   if(profitLocked)
      return LogProfitLimitBlocked(profitLimitPct);
   if(ddLocked)
      return LogAutoCloseDdBlocked(autoClosePct);
   return "";
}

bool RiskLocksEntryAllowed(const bool profitLocked, const bool ddLocked)
{
   return !profitLocked && !ddLocked;
}

#endif // ABF_RISK_LOCKS_MQH
