// ABF Expert - Supply/Demand mother-candle math and gates (FR-047, R-30).
#ifndef ABF_SUPPLY_DEMAND_MATH_MQH
#define ABF_SUPPLY_DEMAND_MATH_MQH

#include "ToolBase.mqh"

bool SdStrongMother(const double body, const double range, const double atr14, const double avgBody20,
                    const double tickVolume, const double avgVol20)
{
   if(range <= 0.0 || atr14 <= 0.0 || avgBody20 <= 0.0 || avgVol20 <= 0.0)
      return false;
   if(body / range < 0.5)
      return false;
   if(body < 0.7 * atr14)
      return false;
   if(range < 1.0 * atr14)
      return false;
   if(body < 1.3 * avgBody20)
      return false;
   if(tickVolume < 0.8 * avgVol20)
      return false;
   return true;
}

// Grade A iff opposite high<=top and low>=bottom; grade B iff body inside bounds with bounded out.
bool SdGradeA(const double oppHigh, const double oppLow, const double top, const double bottom)
{
   return oppHigh <= top && oppLow >= bottom;
}

bool SdGradeB(const double oppOpen, const double oppClose, const double oppHigh, const double oppLow,
              const double top, const double bottom, const double atr14)
{
   double range = top - bottom;
   if(range <= 0.0)
      return false;
   double oppBody = MathAbs(oppClose - oppOpen);
   double out = MathMax(0.0, MathMax(oppHigh - top, bottom - oppLow));
   if(out > 0.25 * range)
      return false;
   if(atr14 > 0.0 && (oppBody / MathMax(atr14, 1e-9)) < 0.0)
      return false;
   return true;
}

bool SdConfirmationStrong(const double confBody, const double atr14)
{
   return atr14 > 0.0 && confBody >= 0.45 * atr14;
}

int SdTouchEpisodes(const int episodes)
{
   return episodes;
}

#endif // ABF_SUPPLY_DEMAND_MATH_MQH
