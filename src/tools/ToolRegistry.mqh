// ABF Expert - tool registry: lifecycle, prefix cleanup and immediate toggling (FR-036, FR-038).
#ifndef ABF_TOOL_REGISTRY_MQH
#define ABF_TOOL_REGISTRY_MQH

#include "ToolBase.mqh"

string g_toolIds[];
string g_toolPrefixes[];
bool g_toolEnabled[];

void ToolRegistryReset()
{
   ArrayResize(g_toolIds, 0);
   ArrayResize(g_toolPrefixes, 0);
   ArrayResize(g_toolEnabled, 0);
}

int ToolRegistryRegister(const string id, const string prefix)
{
   int n = ArraySize(g_toolIds);
   ArrayResize(g_toolIds, n + 1);
   ArrayResize(g_toolPrefixes, n + 1);
   ArrayResize(g_toolEnabled, n + 1);
   g_toolIds[n] = id;
   g_toolPrefixes[n] = prefix;
   g_toolEnabled[n] = false;
   return n;
}

int ToolRegistryFind(const string id)
{
   for(int i = 0; i < ArraySize(g_toolIds); i++)
      if(g_toolIds[i] == id)
         return i;
   return -1;
}

bool ToolRegistryIsEnabled(const string id)
{
   int i = ToolRegistryFind(id);
   return i >= 0 && g_toolEnabled[i];
}

void ToolRegistryInitBuiltins()
{
   ToolRegistryReset();
   ToolRegistryRegister("trendlines", "ABFTL");
   ToolRegistryRegister("ema", "ABFEMA");
   ToolRegistryRegister("ema_box", "ABFEMB");
   ToolRegistryRegister("fibonacci", "ABFFIB");
   ToolRegistryRegister("poc", "ABFPOC");
   ToolRegistryRegister("tfc", "ABFTFC");
   ToolRegistryRegister("fvg", "FVGQS");
   ToolRegistryRegister("ifvg", "ABFIFVG");
   ToolRegistryRegister("structure", "ABFSTR");
   ToolRegistryRegister("orderblock", "FM_OB");
   ToolRegistryRegister("supplydemand", "ABFZ");
   ToolRegistryRegister("rsidiv", "PP_RSIDIV");
   ToolRegistryRegister("candletimer", "DDH_CTIMER");
   ToolRegistryRegister("sessions", "PP_SESS");
   ToolRegistryRegister("ichimoku", "ABFICH");
   ToolRegistryRegister("news", "PP_NEWS");
   ToolRegistryRegister("keylevels", "ABFKL");
}

// Toggle-off deletes exactly this tool's own prefix objects; toggle-on is immediate (FR-036/FR-038).
int ToolRegistryToggle(const long chartId, const string id)
{
   int i = ToolRegistryFind(id);
   if(i < 0)
      return -1;
   g_toolEnabled[i] = !g_toolEnabled[i];
   if(!g_toolEnabled[i])
   {
      for(int k = ObjectsTotal(chartId) - 1; k >= 0; k--)
      {
         string name = ObjectName(chartId, k);
         if(StringFind(name, g_toolPrefixes[i]) == 0)
            ObjectDelete(chartId, name);
      }
   }
   return g_toolEnabled[i] ? 1 : 0;
}

// Synchronous click handler: no timer/deferred state (synthetic-click lag is harness artifact only).
int ToolRegistryOnButtonClick(const long chartId, const string id)
{
   return ToolRegistryToggle(chartId, id);
}

bool ToolRegistryRefreshOnNewBar(const long chartId)
{
   bool any = false;
   for(int i = 0; i < ArraySize(g_toolIds); i++)
      any = any || g_toolEnabled[i];
   return any;
}

#endif // ABF_TOOL_REGISTRY_MQH
