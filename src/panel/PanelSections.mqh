// ABF Expert - panel section classification and collapse shifts (FR-002, R-36 baseline).
#ifndef ABF_PANEL_SECTIONS_MQH
#define ABF_PANEL_SECTIONS_MQH

#include "PanelLayout.mqh"

// Section content y ranges from R-36 post-license baseline (headers at 49/225/349/473 excluded).
int PanelSectionOf(PanelObject &obj)
{
   if(StringFind(obj.name, "DDH_") == 0)
      return -1;
   if(obj.y >= 72 && obj.y < 225)
      return 0;
   if(obj.y >= 248 && obj.y < 349)
      return 1;
   if(obj.y >= 373 && obj.y < 473)
      return 2;
   if(obj.y >= 496 && obj.y < 764)
      return 3;
   return -1;
}

bool PanelIsSectionHeaderObject(const string name, const int section)
{
   return name == "PPUI_SECB_" + IntegerToString(section) ||
          name == "PPUI_SEC_" + IntegerToString(section);
}

int PanelSectionHeaderY(const int section)
{
   switch(section)
   {
      case 0: return 49;
      case 1: return 225;
      case 2: return 349;
      case 3: return 473;
   }
   return -1;
}

// Collapse deallocations sum to 607; reference 800-607=193, R-36 clone 785-607=178.
int PanelSectionShift(const int section)
{
   switch(section)
   {
      case 0: return 148;
      case 1: return 97;
      case 2: return 96;
      case 3: return 266;
   }
   return 0;
}

#endif // ABF_PANEL_SECTIONS_MQH
