// ABF Expert - partial close controls and skip rule (FR-022).
#ifndef ABF_PARTIAL_CLOSE_MQH
#define ABF_PARTIAL_CLOSE_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"
#include "../core/Log.mqh"
#include "../entry/OrderGateway.mqh"

double PartialCloseTargetVolume(const double currentVolume, const double percent, const double volumeStep)
{
   return PartialCloseVolume(currentVolume, percent, volumeStep);
}

bool PartialCloseShouldSkip(const double targetVolume, const double minVolume)
{
   return targetVolume < minVolume || targetVolume <= 0.0;
}

int PartialCloseApply(const string symbol, const long magic, const double percent,
                      const double volumeStep, const double minVolume)
{
   int closed = 0;
   int skipped = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != symbol || (long)PositionGetInteger(POSITION_MAGIC) != magic)
      {
         skipped++;
         continue;
      }
      double currentVolume = PositionGetDouble(POSITION_VOLUME);
      double target = PartialCloseTargetVolume(currentVolume, percent, volumeStep);
      if(PartialCloseShouldSkip(target, minVolume))
      {
         skipped++;
         continue;
      }
      int retcode = 0;
      if(OrderGatewayClosePartial(ticket, target, retcode))
         closed++;
      else
         skipped++;
   }
   if(closed > 0)
      Print(LogPartialClosed((int)percent, closed));
   if(skipped > 0)
      Print(LogPartialSkippedBelowMinimum(skipped));
   return closed;
}

#endif // ABF_PARTIAL_CLOSE_MQH
