// ABF Expert - runtime setup lines/zones/R-grid/RR controls rendering (FR-012..014, FR-018).
// Object names/colors/styles follow captured setup fixtures; quick-RR highlight color is candidate.
#ifndef ABF_RUNTIME_SETUP_UI_MQH
#define ABF_RUNTIME_SETUP_UI_MQH

#include "RuntimeState.mqh"
#include "../entry/RrControls.mqh"
#include "../entry/SetupStyle.mqh"
#include "../entry/Sizing.mqh"
#include "../entry/InputBoxes.mqh"

void RtSetupDeleteAll(const long chartId)
{
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, "PP_LINE_") == 0 || StringFind(name, "PP_ZONE_") == 0 ||
         StringFind(name, "PP_RGRID_") == 0 || StringFind(name, "PP_TXT_") == 0 ||
         StringFind(name, "PP_RR") == 0 || name == "PP_PFLOCK")
         ObjectDelete(chartId, name);
   }
}

void RtSetupHLine(const long chartId, const string name, const double price, const long lineCol,
                  const int style, const int width, const string tooltip, const bool selectable)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(chartId, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineCol);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, style);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, selectable);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
}

void RtSetupTextObj(const long chartId, const string name, const datetime t, const double price,
                    const string text, const long textCol, const int anchor, const int fontSize)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TEXT, 0, t, price);
   ObjectMove(chartId, name, 0, t, price);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, textCol);
   ObjectSetInteger(chartId, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
}

void RtSetupZoneObj(const long chartId, const string name, const datetime t1, const double p1,
                    const datetime t2, const double p2, const long zoneCol)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   ObjectMove(chartId, name, 0, t1, p1);
   ObjectMove(chartId, name, 1, t2, p2);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, zoneCol);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, 0);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
}

void RtSetupButtonObj(const long chartId, const string name, const int x, const int y, const int w,
                      const int h, const string text, const string font, const int fontsize,
                      const long bgCol, const string tooltip)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(chartId, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(chartId, name, OBJPROP_YSIZE, h);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_FONT, font);
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, fontsize);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, 12828350);
   ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, bgCol);
   ObjectSetInteger(chartId, name, OBJPROP_BORDER_COLOR, 4997180);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
   ObjectSetInteger(chartId, name, OBJPROP_STATE, false);
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
}

void RtSetupRender()
{
   long chartId = ChartID();
   if(!g_rtSetup.active)
   {
      RtSetupDeleteAll(chartId);
      return;
   }
   double live = RtLivePrice(g_rtSetup.isBuy);
   double refPrice = g_rtSetup.hasEntryLine ? g_rtSetup.entry : live;
   datetime tEnd = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(tEnd <= 0)
      tEnd = TimeCurrent();
   datetime tStart = tEnd - 35 * 60;
   int firstBar = (int)ChartGetInteger(chartId, CHART_FIRST_VISIBLE_BAR);
   int widthBars = (int)ChartGetInteger(chartId, CHART_WIDTH_IN_BARS);
   datetime visA = iTime(_Symbol, PERIOD_CURRENT, firstBar);
   int lastIdx = firstBar - widthBars + 1;
   if(lastIdx < 0)
      lastIdx = 0;
   datetime visB = iTime(_Symbol, PERIOD_CURRENT, lastIdx);
   datetime tLast = tEnd;
   if(visA > 0 && visB > 0)
   {
      tStart = MathMin(visA, visB);
      tLast = MathMax(visA, visB);
      if(tLast < tEnd)
         tLast = tEnd;
   }
   long entryLineCol = SetupLineColor(0, (long)InpLineColEntry, InpLineSoftPct, g_rtDarkTheme);
   long slLineCol = SetupLineColor(1, (long)InpLineColSL, InpLineSoftPct, g_rtDarkTheme);
   long tpLineCol = SetupLineColor(2, (long)InpLineColTP, InpLineSoftPct, g_rtDarkTheme);
   int lineWidth = SetupLineWidthValue(InpLineWidth);
   RtSetupHLine(chartId, "PP_LINE_SL", g_rtSetup.sl, slLineCol,
                SetupLineStyle(1, InpSLTPDotted), lineWidth, "STOP LOSS - drag to move", true);
   RtSetupHLine(chartId, "PP_LINE_TP", g_rtSetup.tp, tpLineCol,
                SetupLineStyle(2, InpSLTPDotted), lineWidth, "TAKE PROFIT - drag to move", true);
   if(g_rtSetup.hasEntryLine)
      RtSetupHLine(chartId, "PP_LINE_ENTRY", g_rtSetup.entry, entryLineCol, 0, lineWidth,
                   "ENTRY - drag to move", true);
   else if(ObjectFind(chartId, "PP_LINE_ENTRY") >= 0)
      ObjectDelete(chartId, "PP_LINE_ENTRY");
   RtSetupZoneObj(chartId, "PP_ZONE_SL", tStart, refPrice, tLast, g_rtSetup.sl, 15329277);
   RtSetupZoneObj(chartId, "PP_ZONE_TP", tStart, refPrice, tLast, g_rtSetup.tp, 15791073);
   double point = RtPoint();
   double slPts = RtBoxPoints("PPUI_EDIT_SL", InpDefaultSL);
   double tpPts = RtBoxPoints("PPUI_EDIT_TP", InpDefaultTP);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double valuePerPoint = tickSize > 0.0 ? tickValue * point / tickSize : 0.0;
   bool parsed = false;
   string lotsRaw = ObjectGetString(chartId, "PPUI_EDIT_SIZE", OBJPROP_TEXT);
   double lots = SizingActionLots(g_rtSizeMode, lotsRaw, AccountInfoDouble(ACCOUNT_EQUITY),
                                  slPts, valuePerPoint, RtVolumeStep(), RtMinLot(), RtMaxLot(), parsed);
   if(!parsed || lots <= 0.0)
      lots = InpDefaultLot;
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskUsd = lots * slPts * valuePerPoint;
   double tpUsd = lots * tpPts * valuePerPoint;
   double riskPct = balance > 0.0 ? riskUsd / balance * 100.0 : 0.0;
   double tpPct = balance > 0.0 ? tpUsd / balance * 100.0 : 0.0;
   long entryHeadCol = g_rtSetup.isBuy ? 8493320 : 4536050;
   string headText = "BUY STOP";
   if(g_rtSetup.mode == ABF_ENTRY_MARKET)
      headText = g_rtSetup.isBuy ? "MARKET BUY" : "MARKET SELL";
   else if(g_rtSetup.mode == ABF_ENTRY_PSELL)
      headText = "SELL STOP";
   int textSize = SetupTextFontSize(InpLineFontSize);
   int gridSize = SetupGridFontSize(InpLineFontSize);
   RtSetupTextObj(chartId, "PP_TXT_ENTRY", tEnd, refPrice,
                  StringFormat("%.2f  |  %.2f lots", refPrice, lots), 2234131, 4, textSize);
   RtSetupTextObj(chartId, "PP_TXT_ENTRY_H", tEnd, refPrice, headText, entryHeadCol, 4, textSize);
   RtSetupTextObj(chartId, "PP_TXT_SL", tEnd, g_rtSetup.sl,
                  StringFormat("%.2f  |  -$ %.2f (-%.2f%%)  |  %.0f pt",
                               g_rtSetup.sl, riskUsd, riskPct, slPts), 4536050, 4, textSize);
   RtSetupTextObj(chartId, "PP_TXT_SL_H", tEnd, g_rtSetup.sl, "SL", 4536050, 4, textSize);
   RtSetupTextObj(chartId, "PP_TXT_TP", tEnd, g_rtSetup.tp,
                  StringFormat("%.2f  |  +$ %.2f (+%.2f%%)  |  %.0f pt",
                               g_rtSetup.tp, tpUsd, tpPct, tpPts), 8493320, 4, textSize);
   RtSetupTextObj(chartId, "PP_TXT_TP_H", tEnd, g_rtSetup.tp, "TP", 8493320, 4, textSize);
   double gridRisk = MathAbs(live - g_rtSetup.sl);
   if(gridRisk > 0.0)
   {
      for(int n = 1; n <= 5; n++)
      {
         double level = g_rtSetup.isBuy ? live + n * gridRisk : live - n * gridRisk;
         string lineName = "PP_RGRID_L" + IntegerToString(n);
         RtSetupHLine(chartId, lineName, level, 14278836, 2, 1, "", false);
         string textName = "PP_RGRID_T" + IntegerToString(n);
         RtSetupTextObj(chartId, textName, tEnd, level, IntegerToString(n) + "R", 12174967, 4, gridSize);
      }
   }
   if(ObjectFind(chartId, "PP_RRLBL") < 0)
      ObjectCreate(chartId, "PP_RRLBL", OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_XDISTANCE, 1488);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_YDISTANCE, 9);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_ANCHOR, 5);
   ObjectSetString(chartId, "PP_RRLBL", OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_COLOR, 3417635);
   ObjectSetInteger(chartId, "PP_RRLBL", OBJPROP_ZORDER, 100000);
   ObjectSetString(chartId, "PP_RRLBL", OBJPROP_TEXT, LineSetupRrLabel(g_rtSetup, live));
   long lockBg = g_rtRrState.locked ? 7457838 : 4471351;
   RtSetupButtonObj(chartId, "PP_RRLOCK", 1491, 0, 20, 18, "🔓", "Segoe UI Emoji", 9, lockBg,
                    "Click to lock the TP at its current R:R (stays locked for all next trades).");
   for(int n = 1; n <= 5; n++)
   {
      string btnName = "PP_RR_" + IntegerToString(n);
      int x = 1610 - (n - 1) * 24;
      long bg = (g_rtQuickRrActive == n) ? 9539985 : 4471351;
      RtSetupButtonObj(chartId, btnName, x, 0, 22, 18, IntegerToString(n), "Segoe UI", 8, bg, "");
   }
   if(g_rtSetup.mode == ABF_ENTRY_MARKET)
      RtSetupButtonObj(chartId, "PP_PFLOCK", 1409, 80, 22, 20, "🔓", "Segoe UI Emoji", 9,
                       g_rtPriceLockOn ? 7457838 : 4471351,
                       "PRICE LOCK OFF: the SL and the TP stay where they are. Click to make them follow the live market price.");
   else if(ObjectFind(chartId, "PP_PFLOCK") >= 0)
      ObjectDelete(chartId, "PP_PFLOCK");
}

void RtHandleSetupRrButton(const string name)
{
   if(!g_rtSetup.active)
      return;
   double live = RtLivePrice(g_rtSetup.isBuy);
   if(name == "PP_RRLOCK")
      RrControlsToggleLock(g_rtRrState, g_rtSetup, live);
   else if(StringLen(name) == 7 && StringGetCharacter(name, 6) >= '1' &&
           StringGetCharacter(name, 6) <= '5')
   {
      int n = (int)StringGetCharacter(name, 6) - (int)'0';
      RrControlsQuickRr(g_rtSetup, live, (double)n, g_rtRrState);
      g_rtQuickRrActive = n;
   }
   RtSetupRender();
}

void RtSetupUpdateLiveLabel()
{
   if(!g_rtSetup.active)
      return;
   if(ObjectFind(ChartID(), "PP_RRLBL") >= 0)
      ObjectSetString(ChartID(), "PP_RRLBL", OBJPROP_TEXT,
                      LineSetupRrLabel(g_rtSetup, RtLivePrice(g_rtSetup.isBuy)));
}

void RtSetupHandleObjectDrag(const string name)
{
   if(!g_rtSetup.active)
      return;
   double price = ObjectGetDouble(ChartID(), name, OBJPROP_PRICE, 0);
   if(price <= 0.0)
      return;
   if(name == "PP_LINE_SL")
      LineSetupMoveSL(g_rtSetup, price);
   else if(name == "PP_LINE_TP")
      LineSetupMoveTP(g_rtSetup, price);
   else if(name == "PP_LINE_ENTRY" && g_rtSetup.hasEntryLine)
   {
      double delta = price - g_rtSetup.entry;
      g_rtSetup.entry += delta;
      g_rtSetup.sl += delta;
      g_rtSetup.tp += delta;
   }
   else
      return;
   RtSetupRender();
}

#endif // ABF_RUNTIME_SETUP_UI_MQH
