// ABF Expert - BOS/CHoCH structure tool contracts and object pool (FR-045).
#ifndef ABF_STRUCTURE_MQH
#define ABF_STRUCTURE_MQH

#include "StructureMath.mqh"

string StructureTooltip(const bool bos)
{
   if(bos)
      return "Break Of Structure: price CLOSES beyond the last real swing high (uptrend) / swing low (downtrend) - the trend continues";
   return "Change Of Character: price CLOSES beyond the PROTECTED low (uptrend) / protected high (downtrend) - the trend is changing";
}

int StructurePivotWing()
{
   return 5;
}

// Rolling-window evidence (capture004/005/R6/R8/R9/R10/R11): state is built from the
// last 685 closed bars including 2-bar left pivot warmup; the first window event seeds
// trend/protection state and is never rendered.
int StructureProcessBars()
{
   return 685;
}

bool StructureInitialTrendBullish()
{
   return false; // R-20 observed pool start: bearish at index 0 (BOS bearish)
}

#endif // ABF_STRUCTURE_MQH
