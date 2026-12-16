// ABF Expert - Order Block bounded score/grade/selection candidate (FR-046; R-29/R-35).
#ifndef ABF_ORDER_BLOCK_SCORE_MQH
#define ABF_ORDER_BLOCK_SCORE_MQH

#include "OrderBlock.mqh"

// Exact formula is unproven; volume-dominated proxy is explicitly bounded, never parity claim.
int ObBoundedScoreCandidate(const double averageLegVolume, const double volumeRatio)
{
   if(averageLegVolume <= 0.0)
      return 0;
   return (int)MathRound(volumeRatio * 10.0);
}

string ObBoundedGradeCandidate(const int scorePercentile)
{
   if(scorePercentile >= 100)
      return "A";
   if(scorePercentile >= 83)
      return "B";
   return "C";
}

string ObBoundedResiduals()
{
   return "R-29/R-35 bounded: exact score formula, dynamic grade thresholds, residual selection filter";
}

#endif // ABF_ORDER_BLOCK_SCORE_MQH
