// ABF Expert - InpTFStyle alternate TF0..4 vertical close-line runtime (FR-001/036, R-31).
#ifndef ABF_RUNTIME_TF_LINES_MQH
#define ABF_RUNTIME_TF_LINES_MQH

#include "RuntimeState.mqh"
#include "../core/Inputs.mqh"
#include "../tools/TfCloseLines.mqh"

datetime g_rtTfLastClose[5];
bool g_rtTfLineStarted[5];

void RtTfLinesDeletePrefix(const int index)
{
   long chartId = ChartID();
   string prefix = TfCloseLinePrefix(index);
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, prefix) == 0)
         ObjectDelete(chartId, name);
   }
}

void RtTfLinesDeleteAll()
{
   long chartId = ChartID();
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, "PP_TFLINE_") == 0)
         ObjectDelete(chartId, name);
   }
}

void RtTfLinesReset()
{
   RtTfLinesDeleteAll();
   for(int s = 0; s < 5; s++)
   {
      g_rtTfLastClose[s] = 0;
      g_rtTfLineStarted[s] = false;
   }
}

void RtTfLinesInit()
{
   RtTfLinesDeleteAll();
   for(int s = 0; s < 5; s++)
   {
      g_rtTfLastClose[s] = 0;
      g_rtTfLineStarted[s] = false;
      if(InpTFStyle == 1 || !g_rtTfLineOn[s])
         continue;
      ENUM_TIMEFRAMES tf = TfCloseLineTimeframe(s);
      datetime current = iTime(_Symbol, tf, 0);
      if(current > 0)
      {
         g_rtTfLastClose[s] = current;
         g_rtTfLineStarted[s] = true;
      }
   }
}

void RtTfLinesSetEnabled(const int index, const bool enabled)
{
   if(index < 0 || index >= 5)
      return;
   RtTfLinesDeletePrefix(index);
   g_rtTfLineStarted[index] = false;
   g_rtTfLastClose[index] = 0;
   if(!enabled || InpTFStyle == 1)
      return;
   ENUM_TIMEFRAMES tf = TfCloseLineTimeframe(index);
   datetime current = iTime(_Symbol, tf, 0);
   if(current > 0)
   {
      g_rtTfLastClose[index] = current;
      g_rtTfLineStarted[index] = true;
   }
}

// Draw style values are bounded implementation defaults; no reference close-line object was captured (Q-012).
void RtTfLinesDraw(const int index, const datetime closeTime)
{
   long chartId = ChartID();
   string name = TfCloseLineName(index, closeTime);
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_VLINE, 0, closeTime, 0);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, 14278836);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, 2);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "");
}

void RtTfLinesTick()
{
   if(InpTFStyle == 1)
      return;
   for(int s = 0; s < 5; s++)
   {
      if(!g_rtTfLineOn[s])
      {
         g_rtTfLineStarted[s] = false;
         continue;
      }
      ENUM_TIMEFRAMES tf = TfCloseLineTimeframe(s);
      datetime current = iTime(_Symbol, tf, 0);
      if(current <= 0)
         continue;
      if(!g_rtTfLineStarted[s] || g_rtTfLastClose[s] <= 0)
      {
         g_rtTfLastClose[s] = current;
         g_rtTfLineStarted[s] = true;
         continue;
      }
      if(!TfCloseLineShouldDraw(true, g_rtTfLastClose[s], current))
         continue;
      RtTfLinesDraw(s, current);
      g_rtTfLastClose[s] = current;
   }
}

#endif // ABF_RUNTIME_TF_LINES_MQH
