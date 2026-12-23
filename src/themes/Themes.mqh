// ABF Expert - TV Dark/Light chart colors and representative role palette (FR-053; R-21).
#ifndef ABF_THEMES_MQH
#define ABF_THEMES_MQH

long ThemeChartColor(const string property, const bool dark)
{
   if(dark)
   {
      if(property == "background") return 2234131;
      if(property == "foreground") return 12498354;
      if(property == "chart_line") return 12498354;
      if(property == "up") return 10135078;
      if(property == "candle_bull") return 10135078;
      if(property == "down") return 5264367;
      if(property == "candle_bear") return 5264367;
      if(property == "grid") return 2957854;
      if(property == "volume") return 7890010;
      if(property == "bid") return 5264367;
      if(property == "ask") return 10135078;
      if(property == "last") return 16777215;
      if(property == "stop_level") return 5264367;
      return 0;
   }
   if(property == "background") return 16777215;
   if(property == "foreground") return 2234131;
   if(property == "chart_line") return 8813432;
   if(property == "up") return 8493320;
   if(property == "candle_bull") return 8493320;
   if(property == "down") return 4536050;
   if(property == "candle_bear") return 4536050;
   if(property == "grid") return 16446448;
   if(property == "volume") return 13153450;
   if(property == "bid") return 4536050;
   if(property == "ask") return 8493320;
   if(property == "last") return 2234131;
   if(property == "stop_level") return 4536050;
   return 0;
}

int ThemeChartPropertyCount()
{
   return 13;
}

long ThemeBlendColor(const long c0, const long c1, const double t)
{
   double u = MathMax(0.0, MathMin(1.0, t));
   int r = (int)MathRound((c0 & 0xFF) * (1.0 - u) + (c1 & 0xFF) * u);
   int g = (int)MathRound(((c0 >> 8) & 0xFF) * (1.0 - u) + ((c1 >> 8) & 0xFF) * u);
   int b = (int)MathRound(((c0 >> 16) & 0xFF) * (1.0 - u) + ((c1 >> 16) & 0xFF) * u);
   return (long)r | ((long)g << 8) | ((long)b << 16);
}

long ThemeActiveTimeframeColor(const int roleIndex, const bool dark)
{
   long lightRoles[5] = {14440985, 24535, 13107360, 3309568, 2954440};
   long darkRoles[5] = {16742697, 37375, 16466144, 5490688, 4462591};
   if(roleIndex < 0 || roleIndex > 4)
      return 0;
   return dark ? darkRoles[roleIndex] : lightRoles[roleIndex];
}

long ThemeStructureColor(const bool bull, const bool dark)
{
   if(bull)
      return dark ? 7457838 : 8493320;
   return dark ? 3951847 : 4536050;
}

long ThemeNewsColor(const bool dark)
{
   return 15871; // constant family across themes (R-21)
}

long ThemeCloudBlend(const int opacityPct, const long inputColor, const long background)
{
   double alpha = opacityPct / 100.0;
   int r = (int)MathRound(alpha * (inputColor & 0xFF) + (1.0 - alpha) * (background & 0xFF));
   int g = (int)MathRound(alpha * ((inputColor >> 8) & 0xFF) + (1.0 - alpha) * ((background >> 8) & 0xFF));
   int b = (int)MathRound(alpha * ((inputColor >> 16) & 0xFF) + (1.0 - alpha) * ((background >> 16) & 0xFF));
   return (long)r | ((long)g << 8) | ((long)b << 16);
}

void ThemeApplyChart(const long chartId, const bool dark)
{
   ChartSetInteger(chartId, CHART_COLOR_BACKGROUND, ThemeChartColor("background", dark));
   ChartSetInteger(chartId, CHART_COLOR_FOREGROUND, ThemeChartColor("foreground", dark));
   ChartSetInteger(chartId, CHART_COLOR_CHART_LINE, ThemeChartColor("chart_line", dark));
   ChartSetInteger(chartId, CHART_COLOR_CHART_UP, ThemeChartColor("up", dark));
   ChartSetInteger(chartId, CHART_COLOR_CHART_DOWN, ThemeChartColor("down", dark));
   ChartSetInteger(chartId, CHART_COLOR_CANDLE_BULL, ThemeChartColor("candle_bull", dark));
   ChartSetInteger(chartId, CHART_COLOR_CANDLE_BEAR, ThemeChartColor("candle_bear", dark));
   ChartSetInteger(chartId, CHART_COLOR_GRID, ThemeChartColor("grid", dark));
   ChartSetInteger(chartId, CHART_COLOR_VOLUME, ThemeChartColor("volume", dark));
   ChartSetInteger(chartId, CHART_COLOR_BID, ThemeChartColor("bid", dark));
   ChartSetInteger(chartId, CHART_COLOR_ASK, ThemeChartColor("ask", dark));
   ChartSetInteger(chartId, CHART_COLOR_LAST, ThemeChartColor("last", dark));
   ChartSetInteger(chartId, CHART_COLOR_STOP_LEVEL, ThemeChartColor("stop_level", dark));
   // Live reference chart display: grid/volume hidden, bid/ask lines shown (no hollow default candles).
   ChartSetInteger(chartId, CHART_SHOW_GRID, false);
   ChartSetInteger(chartId, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE);
   ChartSetInteger(chartId, CHART_SHOW_BID_LINE, true);
   ChartSetInteger(chartId, CHART_SHOW_ASK_LINE, true);
   ChartRedraw(chartId);
}

#endif // ABF_THEMES_MQH
