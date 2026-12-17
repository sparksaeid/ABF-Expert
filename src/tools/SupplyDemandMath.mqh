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
   if(range < 0.9 * atr14)
      return false;
   if(body < 1.25 * avgBody20)
      return false;
   if(tickVolume < 0.75 * avgVol20)
      return false;
   return true;
}

// Grade A iff opposite high<=top and low>=bottom; grade B iff body inside bounds with bounded out.
bool SdGradeA(const double oppHigh, const double oppLow, const double top, const double bottom)
{
   return oppHigh <= top && oppLow >= bottom;
}

// Live capture evidence: opposite range must fit within the mother range.
bool SdOppositeRangeOk(const double oppRange, const double motherRange)
{
   return oppRange <= motherRange;
}

// Grade B: opposite body inside bounds, body>=0.08 mother range, opposite body/range>=0.17,
// and out<=0.25 mother range; empirical R-30/live gates (capture004/005 bracket .158<.179).
bool SdGradeB(const double oppOpen, const double oppClose, const double oppHigh, const double oppLow,
              const double top, const double bottom, const double atr14)
{
   double range = top - bottom;
   if(range <= 0.0)
      return false;
   double bodyLo = MathMin(oppOpen, oppClose);
   double bodyHi = MathMax(oppOpen, oppClose);
   if(bodyLo < bottom || bodyHi > top)
      return false;
   double body = MathAbs(oppClose - oppOpen);
   if(body < 0.08 * range)
      return false;
   double oppRange = oppHigh - oppLow;
   if(oppRange <= 0.0 || body < 0.17 * oppRange)
      return false;
   double out = MathMax(0.0, MathMax(oppHigh - top, bottom - oppLow));
   if(out > 0.25 * range)
      return false;
   return atr14 > 0.0;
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
