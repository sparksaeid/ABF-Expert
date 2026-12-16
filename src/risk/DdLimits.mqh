// ABF Expert - Daily/Max DD limit edits persisted with observed no-enforcement behavior (FR-034).
#ifndef ABF_DD_LIMITS_MQH
#define ABF_DD_LIMITS_MQH

#include "../core/Inputs.mqh"
#include "../core/State.mqh"
#include "../entry/Sizing.mqh"

string DdLimitsRawTextDisplay(const string rawText)
{
   return SizingRawTextDisplay(rawText);
}

double DdLimitsActionValue(const string rawText, const double fallback)
{
   if(!SizingIsNumericText(rawText))
      return fallback;
   return StringToDouble(rawText);
}

double DdLimitsLoadDaily(const string symbol, const long account)
{
   return StateGetDouble(StatePanelKey(symbol, account, "ddd"), InpDailyDDLimit);
}

double DdLimitsLoadMax(const string symbol, const long account)
{
   return StateGetDouble(StatePanelKey(symbol, account, "ddm"), InpMaxDDLimit);
}

void DdLimitsSaveDaily(const string symbol, const long account, const double value)
{
   StateSetDouble(StatePanelKey(symbol, account, "ddd"), value);
}

void DdLimitsSaveMax(const string symbol, const long account, const double value)
{
   StateSetDouble(StatePanelKey(symbol, account, "ddm"), value);
}

// Observed FR-034: exceeding these values produced no lock, Alert, close or entry block.
bool DdLimitsEnforcesEntryBlock()
{
   return false;
}

#endif // ABF_DD_LIMITS_MQH
