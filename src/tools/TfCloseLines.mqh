// ABF Expert - TFStyle alternate row close-line naming/timeframe helpers (FR-001/036, R-31).
#ifndef ABF_TF_CLOSE_LINES_MQH
#define ABF_TF_CLOSE_LINES_MQH

ENUM_TIMEFRAMES TfCloseLineTimeframe(const int index)
{
   switch(index)
   {
      case 0: return PERIOD_M5;
      case 1: return PERIOD_M15;
      case 2: return PERIOD_M30;
      case 3: return PERIOD_H1;
      case 4: return PERIOD_H4;
   }
   return PERIOD_CURRENT;
}

string TfCloseLinePrefix(const int index)
{
   return "PP_TFLINE_" + IntegerToString(index) + "_";
}

string TfCloseLineName(const int index, const datetime closeTime)
{
   return TfCloseLinePrefix(index) + IntegerToString((long)closeTime);
}

// A line is drawn only when a new candle opens (the previous candle closed) while enabled;
// existing historical closes are not synthesized on init/attach (matches R-31 captures).
bool TfCloseLineShouldDraw(const bool enabled, const datetime lastClose,
                           const datetime currentBarTime)
{
   if(!enabled || currentBarTime <= 0 || lastClose <= 0)
      return false;
   return currentBarTime != lastClose;
}

#endif // ABF_TF_CLOSE_LINES_MQH
