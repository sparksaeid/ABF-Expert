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

string LogPartialClosed(const int percent, const int count)
{
   return StringFormat("ABF Expert: closed %d%% on %d position(s).", percent, count);
}

string LogPartialSkippedBelowMinimum(const int count)
{
   return StringFormat("ABF Expert: %d position(s) skipped (below broker's minimum volume step, or not owned by this EA).", count);
}

string LogClosedProfit(const int closed, const int left)
{
   return StringFormat("ABF Expert: closed %d position(s) in profit, %d left open.", closed, left);
}

string LogClosedLoss(const int closed, const int left)
{
   return StringFormat("ABF Expert: closed %d position(s) in loss, %d left open.", closed, left);
}

string LogRiskFreeSet(const int count)
{
   return StringFormat("ABF Expert: %d position(s) set risk-free (SL moved to spread-safe breakeven).", count);
}

string LogRiskFreeSkipped(const int count)
{
   return StringFormat("ABF Expert: %d position(s) skipped - too close to market/broker stop level, or not owned by this EA.", count);
}

string LogTradeClosedTrailReset()
{
   return "ABF Expert: trade closed - Trail Stop and Profit Trail switched OFF.";
}

string LogAutoCloseStopMoved(const ulong ticket, const double price, const string levelLabel)
{
   return "ABF Expert auto close: stop of ticket " + IntegerToString((long)ticket) + " moved to " +
          DoubleToString(price, 2) + " (" + levelLabel + ")";
}

string LogAutoClosePartialClosed(const double percent, const int levels, const double volume, const ulong ticket)
{
   return StringFormat("ABF Expert auto close: %s%% x %d level(s) -> %s lots closed (ticket %s)",
                       DoubleToString(percent, 0), levels, DoubleToString(volume, 2),
                       IntegerToString((long)ticket));
}

#endif // ABF_LOG_MQH
