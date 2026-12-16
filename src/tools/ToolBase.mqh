// ABF Expert - shared chart tool base helpers and bar model (FR-035/036).
#ifndef ABF_TOOL_BASE_MQH
#define ABF_TOOL_BASE_MQH

struct ToolBar
{
   datetime time;
   double open;
   double high;
   double low;
   double close;
   long tick_volume;
};

long ToolButtonColor(const bool active)
{
   return active ? 7457838 : 4471351;
}

// FR-035: four sub-button texts; on H1 chart they are H4/D1/W1/- (no MN1 observed).
void ToolSubButtonLabels(const ENUM_TIMEFRAMES chartTf, string &labels[])
{
   ArrayResize(labels, 4);
   if(chartTf == PERIOD_H1)
   {
      labels[0] = "H4";
      labels[1] = "D1";
      labels[2] = "W1";
      labels[3] = "-";
      return;
   }
   labels[0] = "M5";
   labels[1] = "M15";
   labels[2] = "M30";
   labels[3] = "H1";
}

void ToolApplyButtonColor(const long chartId, const string name, const bool active)
{
   if(ObjectFind(chartId, name) >= 0)
      ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, ToolButtonColor(active));
}

bool ToolStrictFractalHigh(ToolBar &bars[], const int index, const int wing)
{
   int n = ArraySize(bars);
   if(index - wing < 0 || index + wing >= n)
      return false;
   for(int k = 1; k <= wing; k++)
      if(bars[index].high <= bars[index - k].high || bars[index].high <= bars[index + k].high)
         return false;
   return true;
}

bool ToolStrictFractalLow(ToolBar &bars[], const int index, const int wing)
{
   int n = ArraySize(bars);
   if(index - wing < 0 || index + wing >= n)
      return false;
   for(int k = 1; k <= wing; k++)
      if(bars[index].low >= bars[index - k].low || bars[index].low >= bars[index + k].low)
         return false;
   return true;
}

double ToolAtr14(ToolBar &bars[], const int endIndex)
{
   int start = endIndex - 13;
   if(start < 1 || endIndex >= ArraySize(bars))
      return 0.0;
   double sum = 0.0;
   for(int i = start; i <= endIndex; i++)
   {
      double prevClose = bars[i - 1].close;
      double tr = MathMax(bars[i].high - bars[i].low,
                          MathMax(MathAbs(bars[i].high - prevClose), MathAbs(bars[i].low - prevClose)));
      sum += tr;
   }
   return sum / 14.0;
}

#endif // ABF_TOOL_BASE_MQH
