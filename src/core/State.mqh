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

#endif // ABF_STATE_MQH
