// ABF Expert - Candle Timer overlay toggle and MM:SS updates (FR-049; C089-C091).
#ifndef ABF_CANDLE_TIMER_MQH
#define ABF_CANDLE_TIMER_MQH

string CandleTimerObjectName()
{
   return "DDH_CTIMER";
}

string CandleTimerText(int remainingSeconds)
{
   if(remainingSeconds < 0)
      remainingSeconds = 0;
   int minutes = remainingSeconds / 60;
   int seconds = remainingSeconds % 60;
   return StringFormat("Candle %02d:%02d", minutes, seconds);
}

bool CandleTimerVisible(const bool enabled)
{
   return enabled;
}

void CandleTimerRender(const long chartId, const bool enabled, const int remainingSeconds)
{
   string name = CandleTimerObjectName();
   if(!enabled)
   {
      if(ObjectFind(chartId, name) >= 0)
         ObjectDelete(chartId, name);
      return;
   }
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, 1456);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, 800);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, 2234131);
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
   ObjectSetString(chartId, name, OBJPROP_TEXT, CandleTimerText(remainingSeconds));
}

#endif // ABF_CANDLE_TIMER_MQH
