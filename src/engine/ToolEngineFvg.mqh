// ABF Expert - runtime FVG/IFVG renderers (FR-044; R-27/R-28).
#ifndef ABF_TOOL_ENGINE_FVG_MQH
#define ABF_TOOL_ENGINE_FVG_MQH

#include "../tools/Fvg.mqh"
#include "../tools/Ifvg.mqh"

void RtToolDrawFvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_M1, 500, bars))
      return;
   int id = 0;
   double current = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double nearestAbove = 0.0;
   for(int i = 2; i < ArraySize(bars) - 1 && id < 200; i++)
   {
      FvgZone zone;
      if(!FvgDetectAt(bars, i, ArraySize(bars) - 1, zone))
         continue;
      double fill = FvgFillRatio(bars, i, zone);
      if(FvgStateFromFill(fill) == ABF_FVG_REMOVED)
         continue;
      if(zone.bottom > current &&
         (nearestAbove == 0.0 || zone.bottom - current < nearestAbove))
         nearestAbove = zone.bottom - current;
      RtDrawRectObj(chartId, FvgZoneName(id), zone.time1, zone.top, zone.time2, zone.bottom,
                    zone.isBull ? 49151 : 255, false);
      RtDrawTextObj(chartId, FvgLabelName(id), zone.time1, zone.top, "FVG", 12828350);
      id++;
   }
   string dashName = FvgDashName();
   if(nearestAbove > 0.0)
   {
      if(ObjectFind(chartId, dashName) < 0)
         ObjectCreate(chartId, dashName, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(chartId, dashName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(chartId, dashName, OBJPROP_XDISTANCE, 1645);
      ObjectSetInteger(chartId, dashName, OBJPROP_YDISTANCE, 12);
      ObjectSetInteger(chartId, dashName, OBJPROP_ANCHOR, 6);
      ObjectSetString(chartId, dashName, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(chartId, dashName, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(chartId, dashName, OBJPROP_COLOR, 16777215);
      ObjectSetString(chartId, dashName, OBJPROP_TEXT, FvgDashText(nearestAbove));
      ObjectSetString(chartId, dashName, OBJPROP_TOOLTIP, "");
   }
   else if(ObjectFind(chartId, dashName) >= 0)
      ObjectDelete(chartId, dashName);
}

int RtIfvgFindBar(ToolBar &bars[], const int lastClosed, const datetime target)
{
   for(int i = 0; i <= lastClosed; i++)
      if(bars[i].time == target)
         return i;
   return -1;
}

void RtToolDrawIfvg(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_M1, 500, bars))
      return;
   int n = ArraySize(bars);
   int lastClosed = n - 2;
   int startI = MathMax(2, lastClosed - 200);
   IfvgZone zones[];
   ArrayResize(zones, 0);
   int count = 0;
   for(int i = startI; i < n - 1; i++)
   {
      IfvgZone zone;
      if(!IfvgDetect(bars, i, lastClosed, zone))
         continue;
      int inv = RtIfvgFindBar(bars, lastClosed, zone.time1);
      if(inv < 0)
         continue;
      bool invalid = false;
      for(int j = inv + 1; j <= lastClosed; j++)
      {
         if(zone.isBull && bars[j].close < zone.bottom)
            invalid = true;
         if(!zone.isBull && bars[j].close > zone.top)
            invalid = true;
         if(invalid)
            break;
      }
      if(invalid)
         continue;
      ArrayResize(zones, count + 1);
      zones[count] = zone;
      count++;
   }
   for(int a = 1; a < count; a++)
   {
      IfvgZone key = zones[a];
      int k = a - 1;
      while(k >= 0 && zones[k].time1 < key.time1)
      {
         zones[k + 1] = zones[k];
         k--;
      }
      zones[k + 1] = key;
   }
   datetime t2 = bars[lastClosed].time + 40 * 60;
   datetime labelTime = t2 - 36 * 60;
   for(int id = 0; id < count; id++)
   {
      bool bull = zones[id].isBull;
      double top = zones[id].top;
      double bottom = zones[id].bottom;
      long fillCol = bull ? 15593432 : 14737660;
      long strokeCol = bull ? 10135078 : 5264367;
      string fName = IfvgZoneName(id);
      RtDrawRectObj(chartId, fName, zones[id].time1, top, t2, bottom, fillCol, true);
      ObjectSetInteger(chartId, fName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, fName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, fName, OBJPROP_TOOLTIP,
                      "IFVG " + (bull ? "bullish" : "bearish") + "  " +
                      DoubleToString(bottom, 2) + " - " + DoubleToString(top, 2) +
                      "  (retests " + IntegerToString(zones[id].retests) + ")");
      string oName = IfvgOutlineName(id);
      RtDrawRectObj(chartId, oName, zones[id].time1, top, t2, bottom, strokeCol, false);
      ObjectSetInteger(chartId, oName, OBJPROP_STYLE, 0);
      ObjectSetInteger(chartId, oName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, oName, OBJPROP_TOOLTIP, "\n");
      string mName = IfvgMidName(id);
      RtDrawTrendLine(chartId, mName, zones[id].time1, zones[id].mid, t2, zones[id].mid, strokeCol);
      ObjectSetInteger(chartId, mName, OBJPROP_STYLE, 2);
      ObjectSetInteger(chartId, mName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, mName, OBJPROP_TOOLTIP,
                      "IFVG 50% level  " + DoubleToString(zones[id].mid, 2));
      string lName = IfvgLabelName(id);
      RtDrawTextObj(chartId, lName, labelTime, bull ? bottom : top,
                    IfvgLabelText(bull, zones[id].retests), strokeCol);
      ObjectSetString(chartId, lName, OBJPROP_FONT, "Segoe UI");
      ObjectSetInteger(chartId, lName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chartId, lName, OBJPROP_ANCHOR, bull ? 2 : 0);
      ObjectSetInteger(chartId, lName, OBJPROP_WIDTH, 1);
      ObjectSetString(chartId, lName, OBJPROP_TOOLTIP, "\n");
   }
}

#endif // ABF_TOOL_ENGINE_FVG_MQH
