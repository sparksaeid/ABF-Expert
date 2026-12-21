// ABF Expert - terminal global state key helpers (FR-006/FR-058, D-10).
#ifndef ABF_STATE_MQH
#define ABF_STATE_MQH

string StatePanelKey(const string symbol, const long account, const string suffix)
{
   return "ABF_" + symbol + "_" + IntegerToString(account) + "_" + suffix;
}

string StateAccountInitBalanceKey(const long account, const long magic)
{
   return "ABF_ACC_" + IntegerToString(account) + "_" + IntegerToString(magic) + "_initbal";
}

string StateAccountKey(const long account, const string suffix)
{
   return "ABF_" + IntegerToString(account) + "_" + suffix;
}

double StateGetDouble(const string key, const double fallback)
{
   if(!GlobalVariableCheck(key))
      return fallback;
   return GlobalVariableGet(key);
}

long StateGetLong(const string key, const long fallback)
{
   if(!GlobalVariableCheck(key))
      return fallback;
   return (long)GlobalVariableGet(key);
}

bool StateGetBool(const string key, const bool fallback)
{
   if(!GlobalVariableCheck(key))
      return fallback;
   return GlobalVariableGet(key) != 0.0;
}

void StateSetDouble(const string key, const double value)
{
   GlobalVariableSet(key, value);
}

void StateSetLong(const string key, const long value)
{
   GlobalVariableSet(key, (double)value);
}

void StateSetBool(const string key, const bool value)
{
   GlobalVariableSet(key, value ? 1.0 : 0.0);
}

int StateKnownSuffixCount()
{
   return 34;
}

string StateKnownSuffixAt(const int index)
{
   switch(index)
   {
      case 0: return "panelvis";
      case 1: return "panelx";
      case 2: return "panely";
      case 3: return "sect0";
      case 4: return "sect1";
      case 5: return "sect2";
      case 6: return "sect3";
      case 7: return "sizemode";
      case 8: return "size_lot";
      case 9: return "size_pct";
      case 10: return "size_usd";
      case 11: return "sl";
      case 12: return "tp";
      case 13: return "qr";
      case 14: return "trailon";
      case 15: return "trail";
      case 16: return "ptrailon";
      case 17: return "ptrail";
      case 18: return "autoclose";
      case 19: return "apon";
      case 20: return "acpct";
      case 21: return "plon";
      case 22: return "plpct";
      case 23: return "riskguard";
      case 24: return "riskpct";
      case 25: return "ddd";
      case 26: return "ddm";
      case 27: return "ddlock";
      case 28: return "plock";
      case 29: return "tfl0";
      case 30: return "tfl1";
      case 31: return "tfl2";
      case 32: return "tfl3";
      case 33: return "tfl4";
   }
   return "";
}

bool StateSuffixIsKnown(const string suffix)
{
   for(int i = 0; i < StateKnownSuffixCount(); i++)
      if(StateKnownSuffixAt(i) == suffix)
         return true;
   return false;
}

#endif // ABF_STATE_MQH
