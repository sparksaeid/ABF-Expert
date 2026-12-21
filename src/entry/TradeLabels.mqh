// ABF Expert - open-trade/pending labels, DD open/floating text and SL-lock helpers.
// Pure string/math helpers (FR-019, FR-029, R-31/R-32); no chart or trade calls.
#ifndef ABF_TRADE_LABELS_MQH
#define ABF_TRADE_LABELS_MQH

string TradeSlLabelName(const ulong ticket)
{
   return "PP_RTXT_SL_" + IntegerToString((long)ticket);
}

string TradeSlHeaderName(const ulong ticket)
{
   return TradeSlLabelName(ticket) + "_H";
}

string TradeTpLabelName(const ulong ticket)
{
   return "PP_RTXT_TP_" + IntegerToString((long)ticket);
}

string TradeSlHeaderText()
{
   return "SL";
}

// Signed P/L in account currency for a price move relative to entry (XAUUSD_l tick value/size).
double TradeMoveUsd(const bool isBuy, const double entry, const double price, const double volume,
                    const double tickValue, const double tickSize)
{
   if(tickSize <= 0.0)
      return 0.0;
   double move = isBuy ? price - entry : entry - price;
   return move * volume * tickValue / tickSize;
}

string TradeSignedMoneyText(const double usd)
{
   return (usd >= 0.0 ? "+$ " : "-$ ") + DoubleToString(MathAbs(usd), 2);
}

string TradeSignedPercentText(const double pct)
{
   return (pct >= 0.0 ? "+" : "-") + DoubleToString(MathAbs(pct), 2) + "%";
}

string TradeSlLabelText(const double price, const double usd, const double pct)
{
   return DoubleToString(price, 2) + "  |  " + TradeSignedMoneyText(usd) +
          "  (" + TradeSignedPercentText(pct) + ")";
}

string TradeTpLabelText(const double price, const double usd, const double pct)
{
   return "TP  " + DoubleToString(price, 2) + "  |  " + TradeSignedMoneyText(usd) +
          "  (" + TradeSignedPercentText(pct) + ")";
}

long TradeSignColor(const double value)
{
   return value >= 0.0 ? 8493320 : 4536050;
}

// FR-019: target is risk-free once SL is at or beyond entry in the trade direction.
bool TradeRrIsRiskFree(const bool isBuy, const double entry, const double sl)
{
   return isBuy ? sl >= entry : sl <= entry;
}

double TradeRrCurrent(const bool isBuy, const double entry, const double livePrice, const double initialSl)
{
   double risk = MathAbs(entry - initialSl);
   if(risk <= 0.0)
      return 0.0;
   double move = isBuy ? livePrice - entry : entry - livePrice;
   return move / risk;
}

double TradeRrTarget(const bool isBuy, const double entry, const double tp, const double initialSl)
{
   double risk = MathAbs(entry - initialSl);
   if(risk <= 0.0)
      return 0.0;
   double reward = isBuy ? tp - entry : entry - tp;
   return reward / risk;
}

string TradeRrOpenText(const bool isBuy, const double entry, const double sl, const double tp,
                       const double livePrice, const double initialSl)
{
   if(MathAbs(entry - initialSl) <= 0.0)
      return "";
   double current = TradeRrCurrent(isBuy, entry, livePrice, initialSl);
   string curText = (current >= 0.0 ? "+" : "-") + DoubleToString(MathAbs(current), 2) + "R";
   string targetText = TradeRrIsRiskFree(isBuy, entry, sl)
      ? "risk-free"
      : DoubleToString(TradeRrTarget(isBuy, entry, tp, initialSl), 2) + "R";
   return "R:R  " + curText + "   /   target " + targetText;
}

// R-31: LockSLAfterEntry allows only closer stop moves (BUY up, SELL down).
bool TradeSlMoveAllowed(const bool lockAfterEntry, const bool isBuy, const double oldSl, const double newSl)
{
   if(!lockAfterEntry || oldSl <= 0.0)
      return true;
   // Removing an existing stop (newSl=0) is a risk-increasing change and is never "closer".
   if(newSl <= 0.0)
      return false;
   if(MathAbs(newSl - oldSl) < 1e-9)
      return true;
   return isBuy ? newSl >= oldSl : newSl <= oldSl;
}

ulong TradeLabelTicketFromName(const string name)
{
   string prefixes[3] = {"PP_RTXT_RR_", "PP_RTXT_SL_", "PP_RTXT_TP_"};
   for(int i = 0; i < 3; i++)
   {
      int len = StringLen(prefixes[i]);
      if(StringFind(name, prefixes[i]) != 0)
         continue;
      string rest = StringSubstr(name, len);
      if(StringLen(rest) > 2 && StringSubstr(rest, StringLen(rest) - 2) == "_H")
         rest = StringSubstr(rest, 0, StringLen(rest) - 2);
      return (ulong)StringToInteger(rest);
   }
   return 0;
}

#endif // ABF_TRADE_LABELS_MQH
