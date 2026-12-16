// ABF Expert - higher-TF candle triplets overlays (FR-043).
#ifndef ABF_HIGHER_TF_CANDLES_MQH
#define ABF_HIGHER_TF_CANDLES_MQH

#include "ToolNaming.mqh"
#include "../core/Inputs.mqh"

int ToolTfcObjectCount(const int candleCount)
{
   if(candleCount <= 0)
      return 0;
   return 3 * candleCount; // B/L/U per candle; C113 30->10 yields 30 objects
}

string ToolTfcSlotLabel(const int slot)
{
   return ToolTfcSlotTf(slot);
}

string ToolTfcObjectName(const int slot, const int index, const string part)
{
   return ToolTfcName(slot, index, part);
}

// PPUI_L_TFC is a label row, not a button: click is a no-op (C065/C066).
bool ToolTfcLabelIsButton()
{
   return false;
}

int ToolTfcInputCount()
{
   return InpTFCandleCount;
}

int ToolTfcInputOpacity()
{
   return InpTFCandleOpacity;
}

int ToolTfcInputGapPct()
{
   return InpTFCandleGapPct;
}

#endif // ABF_HIGHER_TF_CANDLES_MQH
