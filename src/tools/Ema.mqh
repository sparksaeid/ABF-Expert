// ABF Expert - EMA group/sub-button object naming and counts (FR-040).
#ifndef ABF_EMA_MQH
#define ABF_EMA_MQH

#include "ToolNaming.mqh"
#include "../core/Inputs.mqh"

double ToolEmaPeriod(const int periodIdx)
{
   switch(periodIdx)
   {
      case 0: return (double)InpEMA1;
      case 1: return (double)InpEMA2;
      case 2: return (double)InpEMA3;
      case 3: return (double)InpEMA4;
      case 4: return (double)InpEMA5;
   }
   return 0.0;
}

// C035: 5*300 + 5 = 1505; C037 M5: 5*63 + 5 = 320 (matches observed object counts).
int ToolEmaObjectCount(const int bars)
{
   if(bars <= 0)
      return 0;
   return 5 * bars + 5;
}

int ToolEmaSegmentCountPerPeriod(const int bars)
{
   return MathMax(0, bars);
}

int ToolEmaBoxObjectCount()
{
   return 7;
}

string ToolEmaBoxName(const string suffix)
{
   return "ABFEMB_" + suffix;
}

bool ToolEmaBarCountInput()
{
   return InpEMABars > 0;
}

void EmaDrawEndLabel(const long chartId, const string labelName, const datetime t, const double price,
                     const double period, const long textColor)
{
   if(!InpEMALabels)
      return;
   if(ObjectFind(chartId, labelName) < 0)
      ObjectCreate(chartId, labelName, OBJ_TEXT, 0, t, price);
   ObjectMove(chartId, labelName, 0, t, price);
   ObjectSetString(chartId, labelName, OBJPROP_TEXT, DoubleToString(period, 0));
   ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 7);
   ObjectSetInteger(chartId, labelName, OBJPROP_COLOR, textColor);
   ObjectSetInteger(chartId, labelName, OBJPROP_ANCHOR, 1);
   ObjectSetInteger(chartId, labelName, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, labelName, OBJPROP_TOOLTIP, "\n");
}

void EmaDeleteBoxObjects(const long chartId)
{
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, "ABFEMB_") == 0)
         ObjectDelete(chartId, name);
   }
}

#endif // ABF_EMA_MQH
