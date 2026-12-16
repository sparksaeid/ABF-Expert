// ABF Expert - high-risk warning dialog text and flow (FR-010).
#ifndef ABF_RISK_WARNING_MQH
#define ABF_RISK_WARNING_MQH

#include "../core/Inputs.mqh"

bool RiskWarningNeeded(const double riskPct, const double thresholdPct)
{
   return riskPct >= thresholdPct;
}

string RiskWarningText(const double riskPct, const double riskUsd, const double thresholdPct)
{
   return StringFormat(
      "This order risks %s%% of your balance ($ %s) if SL is hit.\n"
      "That is above your %s%% warning threshold.\n\n"
      "Open it anyway?",
      DoubleToString(riskPct, 2), DoubleToString(riskUsd, 2), DoubleToString(thresholdPct, 2));
}

// Modal dialog: Yes proceeds, No/dismiss sends no order; no separate Alert/journal line.
bool RiskWarningConfirm(const double riskPct, const double riskUsd, const double thresholdPct)
{
   if(!RiskWarningNeeded(riskPct, thresholdPct))
      return true;
   int answer = MessageBox(RiskWarningText(riskPct, riskUsd, thresholdPct), "ABF Expert",
                           MB_YESNO | MB_ICONWARNING);
   return answer == IDYES;
}

#endif // ABF_RISK_WARNING_MQH
