// ABF Expert - RISK GUARD floating-loss all-trades close (FR-031).
#ifndef ABF_RISK_GUARD_MQH
#define ABF_RISK_GUARD_MQH

#include "../core/Log.mqh"
#include "../entry/OrderGateway.mqh"

bool RiskGuardShouldTrigger(const bool enabled, const double floatingLossPct, const double maxLossPct)
{
   return enabled && floatingLossPct >= maxLossPct;
}

void RiskGuardEvaluate(const string symbol, const long magic, const bool enabled, const double floatingLossPct,
                       const double maxLossPct)
{
   if(!RiskGuardShouldTrigger(enabled, floatingLossPct, maxLossPct))
      return;
   OrderGatewayCloseAllOwned(symbol, magic);
   Print(LogRiskGuardTriggered(floatingLossPct, maxLossPct));
}

#endif // ABF_RISK_GUARD_MQH
