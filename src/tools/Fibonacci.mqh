// ABF Expert - Fibonacci tool contract: swing wing, object names, golden zone and extend bars (FR-041).
#ifndef ABF_FIBONACCI_MQH
#define ABF_FIBONACCI_MQH

#include "FibonacciLevels.mqh"
#include "ToolNaming.mqh"
#include "../core/Inputs.mqh"

// Strict +/-8-bar fractal pivot pair (high/low opposite), last confirmed pair (R-18).
int ToolFibSwingWing()
{
   return InpFibSwing;
}

int ToolFibObjectCountPerSlot()
{
   return 7 + 7 + 1 + 1; // 7 lines + 7 texts + LEG + ZONE = 16
}

string ToolFibLevelLineName(const int slot, const int idx)
{
   return ToolFibName(slot) + "L" + IntegerToString(idx);
}

string ToolFibLevelTextName(const int slot, const int idx)
{
   return ToolFibName(slot) + "L" + IntegerToString(idx) + "T";
}

string ToolFibLegendName(const int slot)
{
   return ToolFibName(slot) + "LEG";
}

string ToolFibZoneName(const int slot)
{
   return ToolFibName(slot) + "ZONE";
}

int ToolFibExtendBars()
{
   return InpFibExtendBars;
}

bool ToolFibGoldenMatchesInputs()
{
   return InpFibGoldenFrom == 0.618 && InpFibGoldenTo == 0.786;
}

#endif // ABF_FIBONACCI_MQH
