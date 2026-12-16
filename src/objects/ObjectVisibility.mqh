// ABF Expert - chart-tool object prefixes and OBJECTS visibility toggle (FR-036, FR-056, R-15).
#ifndef ABF_OBJECT_VISIBILITY_MQH
#define ABF_OBJECT_VISIBILITY_MQH

const int ABF_TOOL_PREFIX_COUNT = 17;

string ObjectToolPrefixAt(const int index)
{
   switch(index)
   {
      case 0: return "ABFTL";
      case 1: return "ABFEMA";
      case 2: return "ABFEMB";
      case 3: return "ABFFIB";
      case 4: return "ABFPOC";
      case 5: return "ABFTFC";
      case 6: return "FVGQS";
      case 7: return "ABFIFVG";
      case 8: return "ABFSTR";
      case 9: return "FM_OB";
      case 10: return "ABFZ";
      case 11: return "PP_RSIDIV";
      case 12: return "DDH_CTIMER";
      case 13: return "PP_SESS";
      case 14: return "ABFICH";
      case 15: return "PP_NEWS";
      case 16: return "ABFKL";
   }
   return "";
}

bool ObjectVisibilityShouldToggle(const string name)
{
   for(int i = 0; i < ABF_TOOL_PREFIX_COUNT; i++)
   {
      string prefix = ObjectToolPrefixAt(i);
      if(prefix != "" && StringFind(name, prefix) == 0)
         return true;
   }
   return false;
}

bool ObjectVisibilityDefaultVisible()
{
   return true; // session-only: resets visible on restart (C098/R-05)
}

bool ObjectVisibilityResetsOnRestart()
{
   return true;
}

long ObjectVisibilityButtonColor(const bool visible)
{
   return visible ? 4471351 : 7457838; // gray when visible/inactive, green when hidden/toggled
}

string ObjectVisibilityButtonName()
{
   return "ABF_OBJ_BTN";
}

// Hidden = OBJ_NO_PERIODS, visible = OBJ_ALL_PERIODS; panel/DDH non-tool objects never toggled.
void ObjectVisibilitySetAll(const long chartId, const bool visible)
{
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(!ObjectVisibilityShouldToggle(name))
         continue;
      ObjectSetInteger(chartId, name, OBJPROP_TIMEFRAMES, visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS);
   }
}

#endif // ABF_OBJECT_VISIBILITY_MQH
