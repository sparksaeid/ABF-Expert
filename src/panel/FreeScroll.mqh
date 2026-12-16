// ABF Expert - FREE SCROLL and auto-scroll-off-in-past behavior (FR-061).
#ifndef ABF_FREE_SCROLL_MQH
#define ABF_FREE_SCROLL_MQH

#include "../core/Inputs.mqh"

void PanelApplyScaleFix(const long chartId, const bool enable)
{
   if(enable)
   {
      ChartSetDouble(chartId, CHART_FIXED_MAX, InpFreeScrollMax);
      ChartSetDouble(chartId, CHART_FIXED_MIN, InpFreeScrollMin);
   }
   ChartSetInteger(chartId, CHART_SCALEFIX, enable ? 1 : 0);
}

// R-31/R-32: true keeps auto-scroll OFF once scrolled into past; false keeps it ON/current.
bool PanelAutoScrollPolicy(const bool autoScrollOffInPast, const bool scrolledIntoPast)
{
   if(autoScrollOffInPast && scrolledIntoPast)
      return false;
   return true;
}

void PanelApplyAutoScroll(const long chartId, const bool autoScrollOffInPast, const bool scrolledIntoPast)
{
   bool autoScroll = PanelAutoScrollPolicy(autoScrollOffInPast, scrolledIntoPast);
   ChartSetInteger(chartId, CHART_AUTOSCROLL, autoScroll ? 1 : 0);
}

void PanelHandleAutoScrollPast(const long chartId, const bool scrolledIntoPast)
{
   PanelApplyAutoScroll(chartId, InpAutoScrollOffInPast, scrolledIntoPast);
}

#endif // ABF_FREE_SCROLL_MQH
