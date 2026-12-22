// ABF Expert - per-slot chart tool lifecycle and refresh (FR-035..043).
#ifndef ABF_TOOL_ENGINE_SLOTS_MQH
#define ABF_TOOL_ENGINE_SLOTS_MQH

string RtSlotPrefix(const string family, const int slot)
{
   if(family == "ema") return "ABFEMA_" + IntegerToString(slot) + "_";
   if(family == "fibonacci") return "ABFFIB_" + IntegerToString(slot) + "_";
   if(family == "poc") return "ABFPOC_" + IntegerToString(slot) + "_";
   if(family == "tfc") return "ABFTFC_" + IntegerToString(slot) + "_";
   if(family == "trendlines")
   {
      ENUM_TIMEFRAMES tf = ToolSlotTimeframe(slot);
      string tfName = ToolTfName(tf);
      if(tfName == "")
         tfName = EnumToString(tf);
      return "ABFTL_" + tfName + "_";
   }
   return "";
}

bool RtEmaSlotsActive()
{
   for(int s = 0; s < 5; s++)
      if(g_rtEmaSlot[s])
         return true;
   return false;
}

void RtToolSlotSync(const long chartId, const string family, const int slot, const bool enabled)
{
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   bool valid = family == "tfc" ? ToolTfcSlotValid(chartTf, slot) : ToolSubSlotValid(chartTf, slot);
   if(!valid)
      return;
   string prefix = RtSlotPrefix(family, slot);
   if(prefix == "")
      return;
   RtToolDeletePrefixObjects(chartId, prefix);
   if(!enabled)
   {
      if(family == "trendlines" && slot == 0)
         RtToolDeletePrefixObjects(chartId, "ABFTL_ROW_");
      if(family == "ema" && !RtEmaSlotsActive())
         RtToolDeletePrefixObjects(chartId, "ABFEMB");
      return;
   }
   if(family == "ema")
   {
      RtToolDrawEmaSlot(chartId, slot);
      RtToolDrawEmaBox(chartId);
   }
   else if(family == "fibonacci")
      RtToolDrawFibSlot(chartId, slot);
   else if(family == "poc")
      RtToolDrawPocSlot(chartId, slot);
   else if(family == "tfc")
      RtToolDrawTfcSlot(chartId, slot);
   else if(family == "trendlines")
      RtToolDrawTrendlinesSlot(chartId, slot);
}

void RtCleanupSimpleToolObjects(const long chartId)
{
   string simpleIds[] = {"news", "candletimer"};
   for(int k = 0; k < 2; k++)
   {
      int idx = ToolRegistryFind(simpleIds[k]);
      if(idx >= 0 && !g_toolEnabled[idx])
         RtToolDeletePrefixObjects(chartId, g_toolPrefixes[idx]);
   }
}

void RtRefreshMultiToolSlots(const long chartId)
{
   string allPrefixes[] = {"ABFEMA_", "ABFEMB", "ABFFIB_", "ABFPOC_", "ABFTFC_", "ABFTL_"};
   for(int i = 0; i < ArraySize(allPrefixes); i++)
      RtToolDeletePrefixObjects(chartId, allPrefixes[i]);
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   bool anyEma = false;
   for(int s = 0; s < 5; s++)
   {
      if(!ToolSubSlotValid(chartTf, s))
         continue;
      if(g_rtEmaSlot[s])
      {
         RtToolDrawEmaSlot(chartId, s);
         anyEma = true;
      }
      if(g_rtFibSlot[s])
         RtToolDrawFibSlot(chartId, s);
      if(g_rtPocSlot[s])
         RtToolDrawPocSlot(chartId, s);
      if(g_rtTlSlot[s])
         RtToolDrawTrendlinesSlot(chartId, s);
   }
   if(anyEma)
      RtToolDrawEmaBox(chartId);
   for(int s = 0; s < 4; s++)
      if(ToolTfcSlotValid(chartTf, s) && g_rtTfcSlot[s])
         RtToolDrawTfcSlot(chartId, s);
}


#endif // ABF_TOOL_ENGINE_SLOTS_MQH
