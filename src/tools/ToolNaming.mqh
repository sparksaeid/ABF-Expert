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

// Standard reference ladder M1..W1; chart TFs between ladder steps floor to the lower step.
int ToolStandardTfIndexForChart(const ENUM_TIMEFRAMES chartTf)
{
   int seconds = PeriodSeconds(chartTf);
   if(seconds >= 604800)
      return 7;
   if(seconds >= 86400)
      return 6;
   if(seconds >= 14400)
      return 5;
   if(seconds >= 3600)
      return 4;
   if(seconds >= 1800)
      return 3;
   if(seconds >= 900)
      return 2;
   if(seconds >= 300)
      return 1;
   return 0;
}

ENUM_TIMEFRAMES ToolStandardTimeframeForIndex(const int index)
{
   switch(index)
   {
      case 0: return PERIOD_M1;
      case 1: return PERIOD_M5;
      case 2: return PERIOD_M15;
      case 3: return PERIOD_M30;
      case 4: return PERIOD_H1;
      case 5: return PERIOD_H4;
      case 6: return PERIOD_D1;
      case 7: return PERIOD_W1;
   }
   return PERIOD_CURRENT;
}

// Sub-buttons 1..4 = next four standard higher TFs after the chart-TF floor (e.g. M1: M5/M15/M30/H1,
// M5/M6/M10/M12: M15/M30/H1/H4, H1: H4/D1/W1, H4: D1/W1, D1: W1; beyond W1 invalid).
bool ToolSubSlotValid(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot < 0 || slot > 4)
      return false;
   if(slot == 0)
      return true;
   return ToolStandardTfIndexForChart(chartTf) + slot <= 7;
}

bool ToolTfcSlotValid(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot < 0 || slot > 3)
      return false;
   return ToolStandardTfIndexForChart(chartTf) + 1 + slot <= 7;
}

ENUM_TIMEFRAMES ToolSlotTimeframeForChart(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot <= 0)
      return chartTf;
   if(slot > 4)
      return chartTf;
   int index = ToolStandardTfIndexForChart(chartTf) + slot;
   if(index > 7)
      return chartTf;
   return ToolStandardTimeframeForIndex(index);
}

ENUM_TIMEFRAMES ToolTfcSlotTimeframeForChart(const ENUM_TIMEFRAMES chartTf, const int slot)
{
   if(slot < 0 || slot > 3)
      return chartTf;
   int index = ToolStandardTfIndexForChart(chartTf) + 1 + slot;
   if(index > 7)
      return chartTf;
   return ToolStandardTimeframeForIndex(index);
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
