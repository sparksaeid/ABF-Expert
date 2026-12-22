// ABF Expert - multi-timeframe tool slot states and button routing (FR-037, FR-040..043).
#ifndef ABF_RUNTIME_TOOLS_MQH
#define ABF_RUNTIME_TOOLS_MQH

#include "RuntimeState.mqh"
#include "../core/State.mqh"
#include "../tools/ToolNaming.mqh"
#include "ToolEngine.mqh"

string RtSlotKey(const string family, const int slot)
{
   if(family == "trendlines") return slot == 0 ? "tlon" : "tlh" + IntegerToString(slot - 1);
   if(family == "ema") return slot == 0 ? "emaon" : "emah" + IntegerToString(slot - 1);
   if(family == "fibonacci") return slot == 0 ? "fibon" : "fibh" + IntegerToString(slot - 1);
   if(family == "poc") return slot == 0 ? "pocon" : "poch" + IntegerToString(slot - 1);
   if(family == "tfc") return "tfc" + IntegerToString(slot);
   return "";
}

bool RtSlotGet(const string family, const int slot)
{
   if(family == "trendlines") return (slot >= 0 && slot < 5) ? g_rtTlSlot[slot] : false;
   if(family == "ema") return (slot >= 0 && slot < 5) ? g_rtEmaSlot[slot] : false;
   if(family == "fibonacci") return (slot >= 0 && slot < 5) ? g_rtFibSlot[slot] : false;
   if(family == "poc") return (slot >= 0 && slot < 5) ? g_rtPocSlot[slot] : false;
   if(family == "tfc") return (slot >= 0 && slot < 4) ? g_rtTfcSlot[slot] : false;
   return false;
}

void RtSlotSet(const string family, const int slot, const bool value)
{
   if(family == "trendlines" && slot >= 0 && slot < 5) g_rtTlSlot[slot] = value;
   else if(family == "ema" && slot >= 0 && slot < 5) g_rtEmaSlot[slot] = value;
   else if(family == "fibonacci" && slot >= 0 && slot < 5) g_rtFibSlot[slot] = value;
   else if(family == "poc" && slot >= 0 && slot < 5) g_rtPocSlot[slot] = value;
   else if(family == "tfc" && slot >= 0 && slot < 4) g_rtTfcSlot[slot] = value;
}

void RtLoadToolSlots()
{
   g_rtTlSlot[0] = StateGetBool(RtKey("tlon"), false);
   g_rtEmaSlot[0] = StateGetBool(RtKey("emaon"), false);
   g_rtFibSlot[0] = StateGetBool(RtKey("fibon"), false);
   g_rtPocSlot[0] = StateGetBool(RtKey("pocon"), false);
   for(int s = 0; s < 5; s++)
      g_rtEmaChip[s] = StateGetBool(RtKey("emachip" + IntegerToString(s)), true);
   for(int s = 1; s < 5; s++)
   {
      string suffix = IntegerToString(s - 1);
      g_rtTlSlot[s] = StateGetBool(RtKey("tlh" + suffix), false);
      g_rtEmaSlot[s] = StateGetBool(RtKey("emah" + suffix), false);
      g_rtFibSlot[s] = StateGetBool(RtKey("fibh" + suffix), false);
      g_rtPocSlot[s] = StateGetBool(RtKey("poch" + suffix), false);
   }
   for(int s = 0; s < 4; s++)
      g_rtTfcSlot[s] = StateGetBool(RtKey("tfc" + IntegerToString(s)), false);
}

void RtSaveToolSlots()
{
   StateSetBool(RtKey("tlon"), g_rtTlSlot[0]);
   StateSetBool(RtKey("emaon"), g_rtEmaSlot[0]);
   StateSetBool(RtKey("fibon"), g_rtFibSlot[0]);
   StateSetBool(RtKey("pocon"), g_rtPocSlot[0]);
   for(int s = 1; s < 5; s++)
   {
      string suffix = IntegerToString(s - 1);
      StateSetBool(RtKey("tlh" + suffix), g_rtTlSlot[s]);
      StateSetBool(RtKey("emah" + suffix), g_rtEmaSlot[s]);
      StateSetBool(RtKey("fibh" + suffix), g_rtFibSlot[s]);
      StateSetBool(RtKey("poch" + suffix), g_rtPocSlot[s]);
   }
   for(int s = 0; s < 5; s++)
      StateSetBool(RtKey("emachip" + IntegerToString(s)), g_rtEmaChip[s]);
   for(int s = 0; s < 4; s++)
      StateSetBool(RtKey("tfc" + IntegerToString(s)), g_rtTfcSlot[s]);
}

bool RtMultiToolButtonInfo(const string name, string &family, int &slot)
{
   family = "";
   slot = 0;
   if(name == "PPUI_BTN_TLINES") { family = "trendlines"; return true; }
   if(StringFind(name, "PPUI_BTN_TLH") == 0)
   {
      family = "trendlines";
      slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
      return true;
   }
   if(name == "PPUI_BTN_EMA") { family = "ema"; return true; }
   if(StringFind(name, "PPUI_BTN_EMAH") == 0)
   {
      family = "ema";
      slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
      return true;
   }
   if(name == "PPUI_BTN_FIBO") { family = "fibonacci"; return true; }
   if(StringFind(name, "PPUI_BTN_FIBH") == 0)
   {
      family = "fibonacci";
      slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
      return true;
   }
   if(name == "PPUI_BTN_POC") { family = "poc"; return true; }
   if(StringFind(name, "PPUI_BTN_POCH") == 0)
   {
      family = "poc";
      slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0' + 1;
      return true;
   }
   if(StringFind(name, "PPUI_BTN_TFC") == 0)
   {
      family = "tfc";
      slot = (int)StringGetCharacter(name, StringLen(name) - 1) - (int)'0';
      return true;
   }
   return false;
}

bool RtSlotButtonActive(const string name)
{
   string family = "";
   int slot = 0;
   if(!RtMultiToolButtonInfo(name, family, slot))
      return false;
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   bool valid = family == "tfc" ? ToolTfcSlotValid(chartTf, slot) : ToolSubSlotValid(chartTf, slot);
   if(!valid)
      return false;
   return RtSlotGet(family, slot);
}

void RtToggleMultiToolButton(const string name)
{
   string family = "";
   int slot = 0;
   if(!RtMultiToolButtonInfo(name, family, slot))
      return;
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   bool valid = family == "tfc" ? ToolTfcSlotValid(chartTf, slot) : ToolSubSlotValid(chartTf, slot);
   if(!valid)
      return;
   bool next = !RtSlotGet(family, slot);
   RtSlotSet(family, slot, next);
   RtToolSlotSync(ChartID(), family, slot, next);
}

bool RtHandleEmaChipClick(const string name)
{
   if(StringFind(name, "ABFEMB_C") != 0 || StringLen(name) != 8)
      return false;
   int chip = (int)StringGetCharacter(name, 7) - (int)'0';
   if(chip < 0 || chip > 4)
      return false;
   g_rtEmaChip[chip] = !g_rtEmaChip[chip];
   for(int s = 0; s < 5; s++)
      if(g_rtEmaSlot[s])
         RtToolSlotSync(ChartID(), "ema", s, true);
   return true;
}

#endif // ABF_RUNTIME_TOOLS_MQH
