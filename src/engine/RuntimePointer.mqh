// ABF Expert - runtime pointer drag, free-scroll policy and trailing close reset (FR-005, FR-025, FR-061).
#ifndef ABF_RUNTIME_POINTER_MQH
#define ABF_RUNTIME_POINTER_MQH

#include "RuntimeState.mqh"
#include "RuntimeTradeUi.mqh"
#include "RuntimePanelSync.mqh"
#include "RuntimePersist.mqh"
#include "../core/Log.mqh"
#include "../panel/PanelFrame.mqh"
#include "../panel/FreeScroll.mqh"
#include "../risk/DrawdownOverlay.mqh"

bool RtOwnedPositionsExist()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if((long)PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return true;
   }
   return false;
}

void RtCheckTrailReset()
{
   if(!g_rtTrailResetPending)
      return;
   if(RtOwnedPositionsExist())
      return;
   g_rtTrailResetPending = false;
   if(g_rtTrailOn || g_rtPtrailOn)
   {
      g_rtTrailOn = false;
      g_rtPtrailOn = false;
      Print(LogTradeClosedTrailReset());
      StateSetBool(RtKey("trailon"), false);
      StateSetBool(RtKey("ptrailon"), false);
      RtSyncPanelButtons();
   }
}

bool RtHitObject(const string name, const int x, const int y)
{
   long chartId = ChartID();
   if(ObjectFind(chartId, name) < 0)
      return false;
   int ox = (int)ObjectGetInteger(chartId, name, OBJPROP_XDISTANCE);
   int oy = (int)ObjectGetInteger(chartId, name, OBJPROP_YDISTANCE);
   int w = (int)ObjectGetInteger(chartId, name, OBJPROP_XSIZE);
   int h = (int)ObjectGetInteger(chartId, name, OBJPROP_YSIZE);
   if(w <= 0 || h <= 0)
   {
      for(int i = 0; i < ArraySize(g_rtPanelBase); i++)
         if(g_rtPanelBase[i].name == name)
         {
            w = g_rtPanelBase[i].width;
            h = g_rtPanelBase[i].height;
            break;
         }
   }
   return x >= ox && x <= ox + w && y >= oy && y <= oy + h;
}

void RtHandleMouseMove(const long lparam, const double dparam, const string sparam)
{
   int x = (int)lparam;
   int y = (int)dparam;
   int flags = (int)StringToInteger(sparam);
   bool left = (flags & 1) != 0;
   if(!left)
   {
      if(g_rtDragMode != 0)
      {
         g_rtDragMode = 0;
         PanelSaveState(_Symbol, RtAccount(), g_rtPanelState);
         RtSaveRuntimeState();
      }
      return;
   }
   if(g_rtDragMode == 0)
   {
      if(RtHitObject("PPUI_HEAD", x, y) || RtHitObject("PPUI_TITLE", x, y) ||
         RtHitObject("ABF_TELEGRAM_TAG", x, y))
      {
         g_rtDragMode = 1;
         g_rtDragLastX = x;
         g_rtDragLastY = y;
         return;
      }
      if(RtHitObject("DDH_BOX", x, y) || RtHitObject("DDH_GRIP", x, y))
      {
         g_rtDragMode = 2;
         g_rtDragLastX = x;
         g_rtDragLastY = y;
         return;
      }
      return;
   }
   int dx = x - g_rtDragLastX;
   int dy = y - g_rtDragLastY;
   if(dx == 0 && dy == 0)
      return;
   g_rtDragLastX = x;
   g_rtDragLastY = y;
   if(g_rtDragMode == 1)
   {
      PanelDragBy(ChartID(), g_rtPanelBase, g_rtPanelState, dx, dy);
      RtSyncPanelTexts();
      RtSyncPanelButtons();
      RtSyncLockIndicators();
   }
   else if(g_rtDragMode == 2)
   {
      g_rtDdOffsetX += dx;
      g_rtDdOffsetY += dy;
      RtTradeUiSync();
      ChartRedraw(ChartID());
   }
}

void RtHandleChartChange()
{
   long chartId = ChartID();
   int first = (int)ChartGetInteger(chartId, CHART_FIRST_VISIBLE_BAR);
   int width = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_BARS);
   int lastIdx = MathMax(0, first - width + 1);
   datetime lastVisible = iTime(_Symbol, PERIOD_CURRENT, lastIdx);
   datetime current = iTime(_Symbol, PERIOD_CURRENT, 0);
   bool inPast = lastVisible > 0 && current > 0 && lastVisible < current;
   PanelHandleAutoScrollPast(chartId, inPast);
   RtSyncSubButtonLabels();
   if(ObjectFind(chartId, "ABF_SHIFTMARK") >= 0)
   {
      int chartPixels = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_PIXELS);
      double shiftPct = ChartGetDouble(chartId, CHART_SHIFT_SIZE);
      if(chartPixels > 0 && shiftPct > 0.0)
      {
         ObjectSetInteger(chartId, "ABF_SHIFTMARK", OBJPROP_XDISTANCE,
            (int)MathRound(chartPixels * (1.0 - shiftPct / 100.0)) + g_rtPanelState.offsetX);
         ObjectSetInteger(chartId, "ABF_SHIFTMARK", OBJPROP_YDISTANCE, 10 + g_rtPanelState.offsetY);
      }
   }
}

#endif // ABF_RUNTIME_POINTER_MQH
