// ABF Expert - timeframe-slot naming contracts per tool family (FR-037).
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
   }
   return "";
}

// EMA/FIB/POC slots 0..4 = current TF, M5, M15, M30, H1.
string ToolSlotTfName(const int slot)
{
   switch(slot)
   {
      case 0: return "current";
      case 1: return "M5";
      case 2: return "M15";
      case 3: return "M30";
      case 4: return "H1";
   }
   return "";
}

// Higher-TF candles slots 0..3 = M5/M15/M30/H1; no current-TF slot.
string ToolTfcSlotTf(const int slot)
{
   switch(slot)
   {
      case 0: return "M5";
      case 1: return "M15";
      case 2: return "M30";
      case 3: return "H1";
   }
   return "";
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

// EMA/FIB/POC/TL slots 0..4: slot0 = chart TF, 1..4 = M5/M15/M30/H1.
ENUM_TIMEFRAMES ToolSlotTimeframe(const int slot)
{
   switch(slot)
   {
      case 1: return PERIOD_M5;
      case 2: return PERIOD_M15;
      case 3: return PERIOD_M30;
      case 4: return PERIOD_H1;
   }
   return (ENUM_TIMEFRAMES)Period();
}

// Higher-TF candles slots 0..3 = M5/M15/M30/H1.
ENUM_TIMEFRAMES ToolTfcSlotTimeframe(const int slot)
{
   switch(slot)
   {
      case 0: return PERIOD_M5;
      case 1: return PERIOD_M15;
      case 2: return PERIOD_M30;
      case 3: return PERIOD_H1;
   }
   return PERIOD_M5;
}

#endif // ABF_TOOL_NAMING_MQH
