// ABF Expert - POC slot names, label texts and theme colors (FR-042, R-26).
#ifndef ABF_POC_MQH
#define ABF_POC_MQH

#include "PocBins.mqh"
#include "ToolNaming.mqh"
#include "../core/Inputs.mqh"

string ToolPocLabelText(const int slot)
{
   if(slot == 0)
      return "POC";
   return ToolSlotTfName(slot) + " POC";
}

long ToolPocSlotColor(const int slot, const bool darkTheme)
{
   long lightColors[5] = {14440985, 24535, 13107360, 3309568, 2954440};
   long darkColors[5] = {16742697, 37375, 16466144, 5490688, 4462591};
   if(slot < 0 || slot > 4)
      return 0;
   return darkTheme ? darkColors[slot] : lightColors[slot];
}

int ToolPocBars()
{
   return InpPOCBars;
}

int ToolPocBins()
{
   return InpPOCBins;
}

#endif // ABF_POC_MQH
