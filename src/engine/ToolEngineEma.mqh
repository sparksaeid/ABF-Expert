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
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1); ObjectSetInteger(chartId, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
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
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, 7457838); ObjectSetInteger(chartId, name, OBJPROP_BORDER_COLOR, 4997180);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 7);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
   ObjectSetInteger(chartId, name, OBJPROP_STATE, false);
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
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
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
}
void RtToolDrawEmaBox(const long chartId)
{
   if(!InpEMALabels) { EmaDeleteBoxObjects(chartId); return; }
   RtEmaBoxBg(chartId, ToolEmaBoxName("BG"), 330, 40, 202, 24, 4997180, 2169368,
              "EMA box - drag it by the dots");
   for(int p = 0; p < 5; p++)
   {
      string bn = ToolEmaBoxName("C" + IntegerToString(p));
      string ptext = DoubleToString(ToolEmaPeriod(p), 0); RtEmaBoxButton(chartId, bn, 350 + 36 * p, 44, 34, 16, ptext,
                     "EMA " + ptext + ": click to show / hide it on every active timeframe");
      ObjectSetInteger(chartId, bn, OBJPROP_BGCOLOR, g_rtEmaChip[p] ? 7457838 : 4471351);
      ObjectSetInteger(chartId, bn, OBJPROP_STATE, g_rtEmaChip[p] ? 1 : 0);
   }
   RtEmaBoxGrip(chartId, ToolEmaBoxName("GRIP"));
}
void RtToolDrawEmaSlot(const long chartId, const int slot)
{
   ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
   if(InpEMABars < 1) return;
   int sourceBars = slot <= 0 ? InpEMABars + 1 : EmaHigherWindowBars(InpEMABars, (ENUM_TIMEFRAMES)Period(), tf);
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, tf, EmaHistoryBars(sourceBars), bars)) return;
   int n = ArraySize(bars), startIndex;
   int lastBar = n - 1;
   if(n < sourceBars || lastBar < 1) return;
   if(slot <= 0)
      startIndex = EmaWindowStartIndex(iTime(_Symbol, PERIOD_CURRENT, InpEMABars), bars, n);
   else
      startIndex = lastBar - (sourceBars - 1);
   if(startIndex < 0) startIndex = 0;
   if(startIndex >= lastBar) return;
   long emaCol = ThemeActiveTimeframeColor(slot, g_rtDarkTheme);
   int periodWidths[5] = {1, 1, 2, 3, 3};
   datetime chartNow = iTime(_Symbol, PERIOD_CURRENT, 0);
   bool appendTail = EmaNeedsLiveTail(chartNow, bars[lastBar].time);
   int segCount = (lastBar - startIndex) + (appendTail ? 1 : 0);
   for(int p = 0; p < 5; p++)
   {
      if(!g_rtEmaChip[p]) continue;
      double period = ToolEmaPeriod(p);
      double emaVals[];
      EmaValues(period, bars, lastBar, emaVals);
      for(int seg = 0; seg < segCount; seg++)
      {
         int a = startIndex + seg;
         int b = (a < lastBar) ? a + 1 : a;
         datetime t1 = bars[a].time;
         datetime t2 = (a < lastBar) ? bars[b].time : chartNow;
         string name = ToolEmaSegmentName(slot, p, seg);
         RtDrawTrendLine(chartId, name, t1, emaVals[a], t2, emaVals[b], emaCol);
         ObjectSetInteger(chartId, name, OBJPROP_WIDTH, periodWidths[p]);
         ObjectSetInteger(chartId, name, OBJPROP_STYLE, 0);
         ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
      }
      string labelName = ToolEmaEndLabelName(slot, p);
      datetime labelTime = appendTail ? chartNow : bars[lastBar].time;
      EmaDrawEndLabel(chartId, labelName, labelTime, emaVals[lastBar],
                      EmaEndLabelText(slot, tf, period), emaCol);
   }
}
void RtToolDrawEma(const long chartId)
{
   RtToolDrawEmaSlot(chartId, 0);
   RtToolDrawEmaBox(chartId);
}
#endif // ABF_TOOL_ENGINE_EMA_MQH
