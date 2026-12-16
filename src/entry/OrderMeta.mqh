// ABF Expert - magic number and order comment metadata (FR-011, R-03).
#ifndef ABF_ORDER_META_MQH
#define ABF_ORDER_META_MQH

#include "../core/Inputs.mqh"

enum ENUM_ABF_COMMENT_KIND
{
   ABF_COMMENT_MARKET = 0,
   ABF_COMMENT_PENDBUY = 1,
   ABF_COMMENT_QUICK = 2,
   ABF_COMMENT_PENDSELL = 3,
   ABF_COMMENT_CLOSE = 4
};

long OrderMagicNumber()
{
   return InpMagic;
}

// Observed suffix = last four digits of account (proven on one account / ASSUMED to generalise).
string OrderAccountSuffix(const long account)
{
   string text = IntegerToString(account);
   int len = StringLen(text);
   if(len <= 4)
      return text;
   return StringSubstr(text, len - 4);
}

string OrderComment(const int kind, const long account)
{
   string suffix = OrderAccountSuffix(account);
   switch(kind)
   {
      case ABF_COMMENT_MARKET: return "ABF-Market#" + suffix;
      case ABF_COMMENT_PENDBUY: return "ABF-PendBuy#" + suffix;
      case ABF_COMMENT_QUICK: return "ABF-Quick#" + suffix;
      case ABF_COMMENT_PENDSELL: return "ABF-PendSell#" + suffix;
      case ABF_COMMENT_CLOSE: return "";
   }
   return "";
}

#endif // ABF_ORDER_META_MQH
