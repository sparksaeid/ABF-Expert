// ABF Expert - runtime EMA group renderer and labels box (FR-040; live R-25 parity).
#ifndef ABF_TOOL_ENGINE_EMA_MQH
#define ABF_TOOL_ENGINE_EMA_MQH
#include "../tools/Ema.mqh"
#include "../themes/Themes.mqh"
void RtEmaBoxBg(const long chartId, const string name, const int x, const int y, const int w,
                const int h, const long col, const long bg, const string tooltip)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(chartId, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(chartId, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, col);
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, 0);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
}
void RtEmaBoxButton(const long chartId, const string name, const int x, const int y, const int w,
                    const int h, const string text, const string tooltip)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(chartId, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(chartId, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, 0);
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, 7457838);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 7);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
   ObjectSetInteger(chartId, name, OBJPROP_STATE, false);
}
void RtEmaBoxGrip(const long chartId, const string name)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, 335);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, 45);
   ObjectSetInteger(chartId, name, OBJPROP_ANCHOR, 0);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, 12828350);
   ObjectSetString(chartId, name, OBJPROP_TEXT, "::");
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "Drag to move the box");
}
void RtToolDrawEmaBox(const long chartId)
{
   RtEmaBoxBg(chartId, ToolEmaBoxName("BG"), 330, 40, 202, 24, 4997180, 2169368,
              "EMA box - drag it by the dots");
   for(int p = 0; p < 5; p++)
   {
      string bn = ToolEmaBoxName("C" + IntegerToString(p));
      string ptext = DoubleToString(ToolEmaPeriod(p), 0);
      RtEmaBoxButton(chartId, bn, 350 + 36 * p, 44, 34, 16, ptext,
                     "EMA " + ptext + ": click to show / hide it on every active timeframe");
      ObjectSetInteger(chartId, bn, OBJPROP_BGCOLOR, g_rtEmaChip[p] ? 7457838 : 4471351);
   }
   RtEmaBoxGrip(chartId, ToolEmaBoxName("GRIP"));
}
void RtToolDrawEmaSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
   int barsRequired = InpEMABars + 1;
   int count = barsRequired + 2500;
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, tf, count, bars)) return;
   int n = ArraySize(bars);
   int lastBar = n - 1;
   int startPoint = lastBar - InpEMABars;
   if(startPoint < 0) return;
   int role = RtTfRole(tf);
   long emaCol = ThemeActiveTimeframeColor(role, g_rtDarkTheme);
   int periodWidths[5] = {1, 1, 2, 3, 3};
   for(int p = 0; p < 5; p++)
   {
      if(!g_rtEmaChip[p])
         continue;
      double period = ToolEmaPeriod(p);
      double alpha = 2.0 / (period + 1.0);
      double emaVals[];
      ArrayResize(emaVals, lastBar + 1);
      double ema = bars[0].close;
      emaVals[0] = ema;
      for(int i = 1; i <= lastBar; i++)
      {
         ema = alpha * bars[i].close + (1.0 - alpha) * ema;
         emaVals[i] = ema;
      }
      for(int seg = 0; seg < InpEMABars; seg++)
      {
         int a = startPoint + seg;
         int b = a + 1;
         string name = ToolEmaSegmentName(slot, p, seg);
         RtDrawTrendLine(chartId, name, bars[a].time, emaVals[a], bars[b].time, emaVals[b], emaCol);
         ObjectSetInteger(chartId, name, OBJPROP_WIDTH, periodWidths[p]);
         ObjectSetInteger(chartId, name, OBJPROP_STYLE, 0);
         ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
      }
      string labelName = ToolEmaEndLabelName(slot, p);
      RtDrawTextObj(chartId, labelName, bars[lastBar].time, emaVals[lastBar],
                    DoubleToString(period, 0), emaCol);
      ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 7);
      ObjectSetInteger(chartId, labelName, OBJPROP_ANCHOR, 1);
      ObjectSetInteger(chartId, labelName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, labelName, OBJPROP_TOOLTIP, "\n");
   }
}
void RtToolDrawEma(const long chartId)
{
   RtToolDrawEmaSlot(chartId, 0);
   RtToolDrawEmaBox(chartId);
}
#endif // ABF_TOOL_ENGINE_EMA_MQH
