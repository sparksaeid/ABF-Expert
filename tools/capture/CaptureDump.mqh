// CaptureDump.mqh — shared dump logic for the reference capture tools.
//
// Writes, for one chart: full object dump (CSV), bar series CSVs,
// chartinfo.txt and a chart screenshot. All paths are relative to
// MQL5\Files. Written from scratch for the evidence-first rebuild;
// see docs/capture-protocol.md section 4.
#ifndef ABF_CAPTURE_DUMP_MQH
#define ABF_CAPTURE_DUMP_MQH

string CapCsvEsc(const string s)
{
   string out = s;
   StringReplace(out, "\\", "\\\\");
   StringReplace(out, "\r", " ");
   StringReplace(out, "\n", "\\n");
   if (StringFind(out, ",") >= 0 || StringFind(out, "\"") >= 0)
   {
      string quoted = out;
      StringReplace(quoted, "\"", "\"\"");
      out = "\"" + quoted + "\"";
   }
   return out;
}

string CapDateTime(const long value)
{
   if (value <= 0)
      return "0";
   return TimeToString((datetime)value, TIME_DATE | TIME_SECONDS);
}

bool CapWriteBars(const string symbol, const ENUM_TIMEFRAMES period,
                  const int count, const string path)
{
   MqlRates rates[];
   ArraySetAsSeries(rates, true);
   const int copied = CopyRates(symbol, period, 0, count, rates);
   if (copied <= 0)
      return false;

   const int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if (handle == INVALID_HANDLE)
      return false;
   FileWriteString(handle, "time,open,high,low,close,tick_volume,spread,real_volume\n");
   for (int i = copied - 1; i >= 0; i--)
   {
      FileWriteString(handle, StringFormat("%s,%.5f,%.5f,%.5f,%.5f,%I64d,%d,%I64d\n",
                                           TimeToString(rates[i].time, TIME_DATE | TIME_SECONDS),
                                           rates[i].open, rates[i].high,
                                           rates[i].low, rates[i].close,
                                           rates[i].tick_volume, rates[i].spread,
                                           rates[i].real_volume));
   }
   FileClose(handle);
   return true;
}

bool CapWriteObjects(const long chart_id, const string path)
{
   const int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if (handle == INVALID_HANDLE)
      return false;

   FileWriteString(handle,
      "seq,name,type,subwindow,anchor,xdistance,ydistance,xsize,ysize,"
      "time1,price1,time2,price2,color,bgcolor,style,width,font,fontsize,"
      "text,tooltip,hidden,zorder,back,selectable,selected,state,scale,angle,timeframes\n");

   const int windows = (int)ChartGetInteger(chart_id, CHART_WINDOWS_TOTAL);
   int seq = 0;
   for (int w = 0; w < windows; w++)
   {
   const int total = ObjectsTotal(chart_id, w, -1);
   for (int i = 0; i < total; i++)
   {
      const string objname = ObjectName(chart_id, i, w, -1);
      if (objname == "")
         continue;
      const long type       = ObjectGetInteger(chart_id, objname, OBJPROP_TYPE);
      const long subwindow  = w;
      const long anchor     = ObjectGetInteger(chart_id, objname, OBJPROP_ANCHOR);
      const long xdist      = ObjectGetInteger(chart_id, objname, OBJPROP_XDISTANCE);
      const long ydist      = ObjectGetInteger(chart_id, objname, OBJPROP_YDISTANCE);
      const long xsize      = ObjectGetInteger(chart_id, objname, OBJPROP_XSIZE);
      const long ysize      = ObjectGetInteger(chart_id, objname, OBJPROP_YSIZE);
      const long time1      = ObjectGetInteger(chart_id, objname, OBJPROP_TIME, 0);
      const long time2      = ObjectGetInteger(chart_id, objname, OBJPROP_TIME, 1);
      const double price1   = ObjectGetDouble(chart_id, objname, OBJPROP_PRICE, 0);
      const double price2   = ObjectGetDouble(chart_id, objname, OBJPROP_PRICE, 1);
      const long obj_color  = ObjectGetInteger(chart_id, objname, OBJPROP_COLOR);
      const long bgcolor    = ObjectGetInteger(chart_id, objname, OBJPROP_BGCOLOR);
      const long style      = ObjectGetInteger(chart_id, objname, OBJPROP_STYLE);
      const long width      = ObjectGetInteger(chart_id, objname, OBJPROP_WIDTH);
      const string fontname = ObjectGetString(chart_id, objname, OBJPROP_FONT);
      const long fontsize   = ObjectGetInteger(chart_id, objname, OBJPROP_FONTSIZE);
      const string text     = ObjectGetString(chart_id, objname, OBJPROP_TEXT);
      const string tooltip  = ObjectGetString(chart_id, objname, OBJPROP_TOOLTIP);
      const long hidden     = ObjectGetInteger(chart_id, objname, OBJPROP_HIDDEN);
      const long zorder     = ObjectGetInteger(chart_id, objname, OBJPROP_ZORDER);
      const long back       = ObjectGetInteger(chart_id, objname, OBJPROP_BACK);
      const long selectable = ObjectGetInteger(chart_id, objname, OBJPROP_SELECTABLE);
      const long selected   = ObjectGetInteger(chart_id, objname, OBJPROP_SELECTED);
      const long state      = ObjectGetInteger(chart_id, objname, OBJPROP_STATE);
      const double scale    = ObjectGetDouble(chart_id, objname, OBJPROP_SCALE);
      const double angle    = ObjectGetDouble(chart_id, objname, OBJPROP_ANGLE);
      const long timeframes = ObjectGetInteger(chart_id, objname, OBJPROP_TIMEFRAMES);

      FileWriteString(handle, StringFormat(
         "%d,%s,%I64d,%I64d,%I64d,%I64d,%I64d,%I64d,%I64d,%s,%.5f,%s,%.5f,"
         "%I64d,%I64d,%I64d,%I64d,%s,%I64d,%s,%s,%I64d,%I64d,%I64d,%I64d,%I64d,%I64d,%.2f,%.1f,%I64d\n",
         seq, CapCsvEsc(objname), type, subwindow, anchor, xdist, ydist, xsize, ysize,
         CapDateTime(time1), price1, CapDateTime(time2), price2,
         obj_color, bgcolor, style, width, CapCsvEsc(fontname), fontsize,
         CapCsvEsc(text), CapCsvEsc(tooltip), hidden, zorder, back,
         selectable, selected, state, scale, angle, timeframes));
      seq++;
   }
   }
   FileClose(handle);
   return true;
}

bool CapWriteChartInfo(const long chart_id, const string path)
{
   const int handle = FileOpen(path, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if (handle == INVALID_HANDLE)
      return false;

   const string symbol = ChartSymbol(chart_id);
   const ENUM_TIMEFRAMES period = ChartPeriod(chart_id);
   const long first_bar = ChartGetInteger(chart_id, CHART_FIRST_VISIBLE_BAR);
   const long width_bars = ChartGetInteger(chart_id, CHART_WIDTH_IN_BARS);
   const datetime first_time = iTime(symbol, period, (int)first_bar);
   const datetime last_time = iTime(symbol, period, (int)MathMax(0, first_bar - width_bars + 1));

   FileWriteString(handle, StringFormat(
      "terminal_build=%I64d\n"
      "chart_id=%I64d\n"
      "symbol=%s\n"
      "period=%d\n"
      "visible_first_bar=%I64d\n"
      "visible_width_bars=%I64d\n"
      "visible_first_time=%s\n"
      "visible_last_time=%s\n"
      "terminal_trade_allowed=%I64d\n"
      "account_trade_allowed=%I64d\n"
      "positions_total=%d\n"
      "orders_total=%d\n"
      "objects_total=%d\n",
      TerminalInfoInteger(TERMINAL_BUILD), chart_id, symbol, (int)period,
      first_bar, width_bars,
      TimeToString(first_time, TIME_DATE | TIME_SECONDS),
      TimeToString(last_time, TIME_DATE | TIME_SECONDS),
      TerminalInfoInteger(TERMINAL_TRADE_ALLOWED),
      AccountInfoInteger(ACCOUNT_TRADE_ALLOWED),
      PositionsTotal(), OrdersTotal(), ObjectsTotal(chart_id, -1, -1)));
   FileWriteString(handle, StringFormat(
      "color_background=%I64d\n"
      "color_foreground=%I64d\n"
      "color_chart_line=%I64d\n"
      "color_chart_up=%I64d\n"
      "color_chart_down=%I64d\n"
      "color_grid=%I64d\n"
      "color_volume=%I64d\n"
      "color_bid=%I64d\n"
      "color_ask=%I64d\n"
      "color_last=%I64d\n"
      "chart_scale_fix=%I64d\n"
      "chart_fixed_min=%.5f\n"
      "chart_fixed_max=%.5f\n",
      ChartGetInteger(chart_id, CHART_COLOR_BACKGROUND),
      ChartGetInteger(chart_id, CHART_COLOR_FOREGROUND),
      ChartGetInteger(chart_id, CHART_COLOR_CHART_LINE),
      ChartGetInteger(chart_id, CHART_COLOR_CHART_UP),
      ChartGetInteger(chart_id, CHART_COLOR_CHART_DOWN),
      ChartGetInteger(chart_id, CHART_COLOR_GRID),
      ChartGetInteger(chart_id, CHART_COLOR_VOLUME),
      ChartGetInteger(chart_id, CHART_COLOR_BID),
      ChartGetInteger(chart_id, CHART_COLOR_ASK),
      ChartGetInteger(chart_id, CHART_COLOR_LAST),
      ChartGetInteger(chart_id, CHART_SCALEFIX),
      ChartGetDouble(chart_id, CHART_PRICE_MIN),
      ChartGetDouble(chart_id, CHART_PRICE_MAX)));
   FileClose(handle);
   return true;
}

// Dumps one chart into folder (relative to MQL5\Files) with the given tag.
bool CapDumpChart(const long chart_id, const string folder, const string tag,
                  const int bars_count)
{
   FolderCreate(folder);
   bool ok = true;

   ok = CapWriteObjects(chart_id, folder + "\\" + tag + "_objects.csv") && ok;
   ok = CapWriteChartInfo(chart_id, folder + "\\" + tag + "_chartinfo.txt") && ok;

   const string symbol = ChartSymbol(chart_id);
   ENUM_TIMEFRAMES tfs[5];
   tfs[0] = ChartPeriod(chart_id);
   tfs[1] = PERIOD_M5;
   tfs[2] = PERIOD_M15;
   tfs[3] = PERIOD_M30;
   tfs[4] = PERIOD_H1;
   for (int i = 0; i < 5; i++)
   {
      bool seen = false;
      for (int j = 0; j < i; j++)
         if (tfs[j] == tfs[i])
            seen = true;
      if (seen)
         continue;
      ok = CapWriteBars(symbol, tfs[i], bars_count,
                        folder + "\\" + tag + "_bars_" + EnumToString(tfs[i]) + ".csv") && ok;
   }

   const string shot = folder + "\\" + tag + "_chart.png";
   ok = ChartScreenShot(chart_id, shot, 1920, 1080) && ok;
   return ok;
}

#endif // ABF_CAPTURE_DUMP_MQH
