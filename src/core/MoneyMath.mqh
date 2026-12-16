// ABF Expert - pure money-path math (NFR-004, FR-TST-002).
// No MT5 terminal, chart, order or global calls in this module.
#ifndef ABF_MONEY_MATH_MQH
#define ABF_MONEY_MATH_MQH

double FloorToStep(double value, double step)
{
   if(step <= 0.0)
      return 0.0;
   double units = MathFloor((value + 1e-9) / step);
   return NormalizeDouble(units * step, 8);
}

double ClampLot(double lot, double step, double minLot, double maxLot)
{
   double floored = FloorToStep(lot, step);
   if(floored < minLot)
      return minLot;
   if(floored > maxLot)
      return maxLot;
   return floored;
}

// FR-007: %RISK lots = floor_to_step((riskPct/100) * equity / (SL_points * valuePerPointPerLot))
double SizingLotsPercentRisk(double riskPct, double accountEquity, double slPoints,
                             double valuePerPointPerLot, double volumeStep)
{
   double perLot = slPoints * valuePerPointPerLot;
   if(perLot <= 0.0)
      return 0.0;
   return FloorToStep((riskPct / 100.0) * accountEquity / perLot, volumeStep);
}

// FR-007: $RISK lots = floor_to_step(riskUSD / (SL_points * valuePerPointPerLot))
double SizingLotsRiskUsd(double riskUsd, double slPoints, double valuePerPointPerLot,
                         double volumeStep)
{
   double perLot = slPoints * valuePerPointPerLot;
   if(perLot <= 0.0)
      return 0.0;
   return FloorToStep(riskUsd / perLot, volumeStep);
}

// FR-018 live R:R formula (no extra spread/cost term, R-02/R-03).
double RrRatio(bool isBuy, double price, double sl, double tp)
{
   if(isBuy)
   {
      double risk = price - sl;
      if(risk == 0.0)
         return 0.0;
      return (tp - price) / risk;
   }
   double riskSell = sl - price;
   if(riskSell == 0.0)
      return 0.0;
   return (price - tp) / riskSell;
}

// FR-018 target TP for a live R:R value (used by quick-RR/lock controls).
double RrTakeProfit(bool isBuy, double price, double sl, double rr)
{
   if(isBuy)
      return price + rr * (price - sl);
   return price - rr * (sl - price);
}

// FR-022 partial close share of current volume, floored to volume step.
double PartialCloseVolume(double currentVolume, double percent, double volumeStep)
{
   return FloorToStep(currentVolume * percent / 100.0, volumeStep);
}

// FR-029 observed DD formulas (equity base; sign follows profit/loss).
double TotalDdPercent(double equity, double initialBalance)
{
   if(initialBalance == 0.0)
      return 0.0;
   return 100.0 * (equity - initialBalance) / initialBalance;
}

double DailyDdPercent(double equity, double dayBalance)
{
   if(dayBalance == 0.0)
      return 0.0;
   return 100.0 * (equity - dayBalance) / dayBalance;
}

#endif // ABF_MONEY_MATH_MQH
