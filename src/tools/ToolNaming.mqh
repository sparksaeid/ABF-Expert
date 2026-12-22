// ABF Expert - timeframe-slot naming contracts per tool family (FR-035/FR-037).
#ifndef ABF_TOOL_NAMING_MQH
#define ABF_TOOL_NAMING_MQH

string ToolTfName(const ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1: return "M1";
      case PERIOD_M5: return "M5";
      case PERIOD_M15: return "M15";
      case PERIOD_M30: return "M30";
      case PERIOD_H1: return "H1";
      case PERIOD_H4: return "H4";
      case PERIOD_D1: return "D1";
      case PERIOD_W1: return "W1";
   }
   return "";
}

// Chart-TF-aware sub-button validity. On H1 the four sub-buttons are H4/D1/W1/-:
// the fourth '-' slot is a no-op (no MN1 observed), while M1-family has four usable slots.
bool ToolSubSlotValid(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot < 0)
      return false;
   if(chartTf == PERIOD_H1)
      return slot <= 3;
   return slot <= 4;
}

bool ToolTfcSlotValid(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot < 0)
      return false;
   if(chartTf == PERIOD_H1)
      return slot <= 2;
   return slot <= 3;
}

// EMA/FIB/POC/TL sub-buttons: on H1 slots 1..3 = H4/D1/W1 (slot 4 '-' invalid);
// otherwise slots 1..4 = M5/M15/M30/H1. Slot 0 is always the current chart TF.
ENUM_TIMEFRAMES ToolSlotTimeframeForChart(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot <= 0)
      return chartTf;
   if(chartTf == PERIOD_H1)
   {
      switch(slot)
      {
         case 1: return PERIOD_H4;
         case 2: return PERIOD_D1;
         case 3: return PERIOD_W1;
      }
      return chartTf;
   }
   switch(slot)
   {
      case 1: return PERIOD_M5;
      case 2: return PERIOD_M15;
      case 3: return PERIOD_M30;
      case 4: return PERIOD_H1;
   }
   return chartTf;
}

// Higher-TF candles slots: on H1 slots 0..2 = H4/D1/W1 (slot 3 '-' invalid);
// otherwise slots 0..3 = M5/M15/M30/H1.
ENUM_TIMEFRAMES ToolTfcSlotTimeframeForChart(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(chartTf == PERIOD_H1)
   {
      switch(slot)
      {
         case 0: return PERIOD_H4;
         case 1: return PERIOD_D1;
         case 2: return PERIOD_W1;
      }
      return PERIOD_H4;
   }
   switch(slot)
   {
      case 0: return PERIOD_M5;
      case 1: return PERIOD_M15;
      case 2: return PERIOD_M30;
      case 3: return PERIOD_H1;
   }
   return PERIOD_M5;
}

ENUM_TIMEFRAMES ToolSlotTimeframe(const int slot)
{
   return ToolSlotTimeframeForChart((ENUM_TIMEFRAMES)Period(), slot);
}

ENUM_TIMEFRAMES ToolTfcSlotTimeframe(const int slot)
{
   return ToolTfcSlotTimeframeForChart((ENUM_TIMEFRAMES)Period(), slot);
}

// Human-readable slot names for POC labels and TFC labels.
string ToolSlotTfName(const int slot)
{
   if(slot == 0)
      return "current";
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   if(!ToolSubSlotValid(chartTf, slot))
      return "";
   return ToolTfName(ToolSlotTimeframeForChart(chartTf, slot));
}

string ToolTfcSlotTf(const int slot)
{
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   if(!ToolTfcSlotValid(chartTf, slot))
      return "";
   return ToolTfName(ToolTfcSlotTimeframeForChart(chartTf, slot));
}

string ToolTrendlineName(const ENUM_TIMEFRAMES tf, const bool resistance)
{
   return "ABFTL_" + ToolTfName(tf) + (resistance ? "_R" : "_S");
}

string ToolEmaSegmentName(const int slot, const int periodIdx, const int segIdx)
{
   return "ABFEMA_" + IntegerToString(slot) + "_" + IntegerToString(periodIdx) + "_" + IntegerToString(segIdx);
}

string ToolEmaEndLabelName(const int slot, const int periodIdx)
{
   return "ABFEMA_" + IntegerToString(slot) + "_" + IntegerToString(periodIdx) + "_T";
}

string ToolFibName(const int slot)
{
   return "ABFFIB_" + IntegerToString(slot) + "_";
}

string ToolPocLineName(const int slot)
{
   return "ABFPOC_" + IntegerToString(slot) + "_L";
}

string ToolTfcName(const int slot, const int index, const string part)
{
   return "ABFTFC_" + IntegerToString(slot) + "_" + IntegerToString(index) + "_" + part;
}

#endif // ABF_TOOL_NAMING_MQH
