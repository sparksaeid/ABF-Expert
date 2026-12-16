// ABF Expert - Key Levels object names, cleanup prefix and gating (FR-050; R-19).
#ifndef ABF_KEY_LEVELS_MQH
#define ABF_KEY_LEVELS_MQH

#include "KeyLevelsData.mqh"

string KeyLevelsLineName(const ENUM_TIMEFRAMES tf, const int index)
{
   return "ABFKL_" + EnumToString(tf) + "_L" + IntegerToString(index);
}

string KeyLevelsTextName(const ENUM_TIMEFRAMES tf, const int index)
{
   return "ABFKL_" + EnumToString(tf) + "_T" + IntegerToString(index);
}

string KeyLevelsObjectPrefix()
{
   return "ABFKL";
}

bool KeyLevelsNoAbgkaPrefix()
{
   return true;
}

#endif // ABF_KEY_LEVELS_MQH
