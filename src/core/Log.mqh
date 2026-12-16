// ABF Expert - verbatim journal/Alert templates for order failures and cancel (FR-015/016/017/059).
#ifndef ABF_LOG_MQH
#define ABF_LOG_MQH

string LogBrokerFailure(int retcode, const string brokerText, const int minPoints)
{
   if(retcode == 10016)
      return "ABF Expert: the order was NOT placed - the broker answered: invalid stops (code 10016) - the entry / SL / TP is too close to the market price. This broker needs at least " + IntegerToString(minPoints) + " points.";
   if(retcode == 10018)
      return "ABF Expert: the order was NOT placed - the broker answered: market closed (code 10018) - the market is closed for this symbol.";
   if(retcode == 10031)
      return "ABF Expert: the order was NOT placed - the broker answered: no connection (code 10031)";
   return "ABF Expert: the order was NOT placed - the broker answered: " + brokerText + " (code " + IntegerToString(retcode) + ")";
}

string LogNoOrderTypeText()
{
   return "ABF Expert: the order was NOT placed - no order type is selected - press P.BUY, P.SELL or MARKET first, place the lines, then press SET.";
}

string LogMissingLinesText()
{
   return "ABF Expert: the order was NOT placed - the SL / TP lines are not on the chart - press the mode button (P.BUY / P.SELL / MARKET) again.";
}

string LogCancelledPending(int count)
{
   return StringFormat("ABF Expert: %d pending order(s) cancelled by the CANCEL button / its keyboard shortcut.", count);
}

void LogEmitAlertAndJournal(const string text)
{
   Alert(text);
   Print(text);
}

#endif // ABF_LOG_MQH
