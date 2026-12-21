// ABF Expert - runtime edit-box steppers and shared news fetch helper.
#ifndef ABF_RUNTIME_CONTROLS_MQH
#define ABF_RUNTIME_CONTROLS_MQH

#include "RuntimeState.mqh"
#include "../entry/Sizing.mqh"
#include "../entry/InputBoxes.mqh"
#include "../news/FfNews.mqh"

void RtSetEditText(const string objectName, const string text)
{
   if(ObjectFind(ChartID(), objectName) >= 0)
      ObjectSetString(ChartID(), objectName, OBJPROP_TEXT, text);
}

void RtStepBox(const string editName, const string kind, const int direction)
{
   string raw = ObjectGetString(ChartID(), editName, OBJPROP_TEXT);
   string next = raw;
   if(kind == "SIZE")
      next = SizingStepOtherText(raw, g_rtSizeMode, direction);
   else if(kind == "SL" || kind == "TP")
      next = InputStepPointsText(raw, direction);
   else if(kind == "QR")
      next = InputRrStepText(raw, direction);
   // shortcut: stepper deltas for trail/auto-close/limit/risk/initial-balance are not captured;
   // upgrade when a stepper observation exists for that field.
   RtSetEditText(editName, next);
}

void RtHandleStepper(const string name)
{
   int direction = StringFind(name, "_P") > 0 ? 1 : -1;
   if(name == "PPUI_STP_SIZE_M" || name == "PPUI_STP_SIZE_P")
      RtStepBox("PPUI_EDIT_SIZE", "SIZE", direction);
   else if(name == "PPUI_STP_SL_M" || name == "PPUI_STP_SL_P")
      RtStepBox("PPUI_EDIT_SL", "SL", direction);
   else if(name == "PPUI_STP_TP_M" || name == "PPUI_STP_TP_P")
      RtStepBox("PPUI_EDIT_TP", "TP", direction);
   else if(name == "PPUI_STP_QR_M" || name == "PPUI_STP_QR_P")
      RtStepBox("PPUI_EDIT_QR", "QR", direction);
   else if(name == "PPUI_STP_TRAIL_M" || name == "PPUI_STP_TRAIL_P")
      RtStepBox("PPUI_EDIT_TRAIL", "TRAIL", direction);
   else if(name == "PPUI_STP_PTRAIL_M" || name == "PPUI_STP_PTRAIL_P")
      RtStepBox("PPUI_EDIT_PTRAIL", "PTRAIL", direction);
   else if(name == "PPUI_STP_AP_M" || name == "PPUI_STP_AP_P")
      RtStepBox("PPUI_EDIT_APARTIAL", "AP", direction);
   else if(name == "PPUI_STP_AC_M" || name == "PPUI_STP_AC_P")
      RtStepBox("PPUI_EDIT_AUTOCLOSE", "AC", direction);
   else if(name == "PPUI_STP_PL_M" || name == "PPUI_STP_PL_P")
      RtStepBox("PPUI_EDIT_PLIMIT", "PL", direction);
   else if(name == "PPUI_STP_RISK_M" || name == "PPUI_STP_RISK_P")
      RtStepBox("PPUI_EDIT_RISKPCT", "RISK", direction);
   else if(name == "PPUI_STP_DDD_M" || name == "PPUI_STP_DDD_P")
      RtStepBox("PPUI_EDIT_DD_DAILY", "DDD", direction);
   else if(name == "PPUI_STP_DDM_M" || name == "PPUI_STP_DDM_P")
      RtStepBox("PPUI_EDIT_DD_MAX", "DDM", direction);
   else if(name == "PPUI_STP_BAL_M" || name == "PPUI_STP_BAL_P")
      RtStepBox("PPUI_EDIT_INITBAL", "BAL", direction);
}

void RtClearNewsObjects()
{
   for(int i = ObjectsTotal(ChartID()) - 1; i >= 0; i--)
   {
      string name = ObjectName(ChartID(), i);
      if(StringFind(name, "PP_NEWS") == 0)
         ObjectDelete(ChartID(), name);
   }
}

void RtFetchAndPlotNews()
{
   string body = "";
   int ageMinutes = -1;
   if(FfNewsLoadCache(body, ageMinutes) && FfNewsCacheFresh(ageMinutes))
   {
      RtClearNewsObjects();
      int events = 0;
      int lines = 0;
      FfNewsPlotSelected(ChartID(), body, InpNewsIncludeMedium, events, lines);
      g_rtNewsLastFetch = 0;
      g_rtNewsRetryPending = false;
      Print(FfNewsLoadedCacheLog(events, ageMinutes));
      return;
   }
   string headers = "";
   int code = FfNewsRequest(body, headers);
   if(code <= 0)
   {
      g_rtNewsLastFetch = TimeCurrent();
      g_rtNewsRetryPending = true;
      Print(FfNewsFailureLog(4014));
      return;
   }
   FfNewsSaveCache(body);
   RtClearNewsObjects();
   int events = 0;
   int lines = 0;
   FfNewsPlotSelected(ChartID(), body, InpNewsIncludeMedium, events, lines);
   g_rtNewsLastFetch = 0;
   g_rtNewsRetryPending = false;
   Print(FfNewsLoadedFreshLog(events));
}

#endif // ABF_RUNTIME_CONTROLS_MQH
