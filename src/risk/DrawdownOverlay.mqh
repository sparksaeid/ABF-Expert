// ABF Expert - drawdown overlay text, colors, drag offsets and DAYBAL rollover (FR-029).
#ifndef ABF_DRAWDOWN_OVERLAY_MQH
#define ABF_DRAWDOWN_OVERLAY_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"
#include "../core/State.mqh"

string DdSignedPercent(const double pct)
{
   string sign = pct >= 0.0 ? "+" : "-";
   return sign + DoubleToString(MathAbs(pct), 2) + "%";
}

string DdDailyText(const double dailyPct)
{
   return "Daily DD:  " + DdSignedPercent(dailyPct);
}

string DdTotalText(const double totalPct)
{
   return "Total DD:  " + DdSignedPercent(totalPct);
}

long DdTextColor(const double pct)
{
   if(pct >= 0.0)
      return 7457838;
   return 3951847;
}

bool DdShouldRollover(const long storedDayKey, const long currentDayKey)
{
   return storedDayKey != currentDayKey;
}

void DdUpdateDayBalance(const long account, const long currentDayKey, const double balance,
                        double &dayBalance, long &storedDayKey)
{
   storedDayKey = StateGetLong(StateAccountKey(account, "DAYKEY"), 0);
   dayBalance = StateGetDouble(StateAccountKey(account, "DAYBAL"), balance);
   if(DdShouldRollover(storedDayKey, currentDayKey))
   {
      dayBalance = balance;
      storedDayKey = currentDayKey;
      StateSetLong(StateAccountKey(account, "DAYKEY"), currentDayKey);
      StateSetDouble(StateAccountKey(account, "DAYBAL"), dayBalance);
   }
}

// Owner Q-016/ADR-0005: when the clone magic key is missing or still equals the auto-seeded
// day balance, seed/adopt the documented reference magic initial balance read-only so Total DD
// matches the main expert; the reference key itself is never written.
bool DdShouldAdoptReferenceInitBal(const double ownInitBal, const double dayBalance,
                                   const double referenceInitBal, const bool hasReferenceInitBal)
{
   if(!hasReferenceInitBal || ownInitBal <= 0.0 || dayBalance <= 0.0 || referenceInitBal <= 0.0)
      return false;
   if(MathAbs(referenceInitBal - ownInitBal) < 0.005)
      return false;
   return MathAbs(ownInitBal - dayBalance) < 0.005;
}

double DdSeedInitialBalance(const long account, const long magic, const double balance)
{
   if(InpInitialBalance > 0.0)
      return InpInitialBalance;
   if(magic != 990011)
   {
      string refKey = StateAccountInitBalanceKey(account, 990011);
      if(GlobalVariableCheck(refKey) && GlobalVariableGet(refKey) > 0.0)
         return GlobalVariableGet(refKey);
   }
   return balance;
}

double DdResolveInitialBalance(const long account, const long magic, const double dayBalance,
                               bool &changed)
{
   changed = false;
   string ownKey = StateAccountInitBalanceKey(account, magic);
   if(!GlobalVariableCheck(ownKey))
   {
      double seed = DdSeedInitialBalance(account, magic, AccountInfoDouble(ACCOUNT_BALANCE));
      StateSetDouble(ownKey, seed);
      changed = true;
      return seed;
   }
   double own = GlobalVariableGet(ownKey);
   if(magic != 990011)
   {
      string refKey = StateAccountInitBalanceKey(account, 990011);
      bool hasRef = GlobalVariableCheck(refKey);
      double refBal = hasRef ? GlobalVariableGet(refKey) : 0.0;
      if(DdShouldAdoptReferenceInitBal(own, dayBalance, refBal, hasRef))
      {
         own = refBal;
         StateSetDouble(ownKey, own);
         changed = true;
      }
   }
   return own;
}

void DdOverlayShiftOffsets(int &offsetX, int &offsetY, const int dx, const int dy)
{
   offsetX += dx;
   offsetY += dy;
}

void DdOverlayApplyObject(const long chartId, const string name, const ENUM_OBJECT type, const int x, const int y,
                          const int width, const int height, const string text, const string tooltip,
                          const string font, const int fontSize, const long textColor, const long bgColor)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, type, 0, 0, 0);
   ObjectSetInteger(chartId, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chartId, name, OBJPROP_YDISTANCE, y);
   if(type != OBJ_LABEL)
   {
      ObjectSetInteger(chartId, name, OBJPROP_XSIZE, width);
      ObjectSetInteger(chartId, name, OBJPROP_YSIZE, height);
      ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, bgColor);
      if(type == OBJ_RECTANGLE_LABEL)
         ObjectSetInteger(chartId, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   }
   ObjectSetString(chartId, name, OBJPROP_FONT, font);
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, textColor);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, tooltip);
   ObjectSetInteger(chartId, name, OBJPROP_ZORDER, 100000);
}

void DdOverlayRender(const long chartId, const double dailyPct, const double totalPct,
                     const int offsetX, const int offsetY)
{
   DdOverlayApplyObject(chartId, "DDH_BOX", OBJ_RECTANGLE_LABEL, 1442 + offsetX, 819 + offsetY, 170, 62, "",
      "Drag with the mouse to move this box (and the lines above it) anywhere on the chart", "", 0, 4997180, 2169368);
   DdOverlayApplyObject(chartId, "DDH_GRIP", OBJ_LABEL, 1594 + offsetX, 823 + offsetY, 6, 15, "::", "",
      "Segoe UI Semibold", 9, 12828350, 0);
   DdOverlayApplyObject(chartId, "DDH_DAILY", OBJ_LABEL, 1456 + offsetX, 829 + offsetY, 99, 15, DdDailyText(dailyPct), "",
      "Segoe UI Semibold", 9, DdTextColor(dailyPct), 0);
   DdOverlayApplyObject(chartId, "DDH_TOTAL", OBJ_LABEL, 1456 + offsetX, 853 + offsetY, 94, 15, DdTotalText(totalPct), "",
      "Segoe UI Semibold", 9, DdTextColor(totalPct), 0);
}

string DdDurationText(const int elapsedSeconds)
{
   int sec = MathMax(0, elapsedSeconds);
   int hours = sec / 3600;
   int mins = (sec % 3600) / 60;
   int secs = sec % 60;
   return StringFormat("%02d:%02d:%02d", hours, mins, secs);
}

string DdOpenText(const int openCount, const int elapsedSeconds, const int okSec)
{
   if(openCount <= 0)
      return "";
   // shortcut: plural >1 trade wording was not captured (only one open trade observed), upgrade on multi-trade capture.
   string noun = openCount == 1 ? " trade open " : " trades open ";
   string text = IntegerToString(openCount) + noun + DdDurationText(elapsedSeconds);
   if(elapsedSeconds >= okSec)
      text += "  ok";
   return text;
}

long DdOpenColor(const int elapsedSeconds, const int okSec)
{
   return elapsedSeconds >= okSec ? 8493320 : 2234131;
}

string DdFloatingText(const double floatingPct, const double floatingUsd)
{
   string sign = floatingUsd >= 0.0 ? "+" : "-";
   return "Floating " + sign + DoubleToString(MathAbs(floatingPct), 2) + "% (" + sign + "$ " +
          DoubleToString(MathAbs(floatingUsd), 2) + ")";
}

long DdFloatingColor(const double floatingUsd)
{
   return floatingUsd >= 0.0 ? 8493320 : 4536050;
}

// Expanded overlay lines sit above the base box (R-31/R-32); omitted while flat.
void DdOverlayRenderTrades(const long chartId, const double dailyPct, const double totalPct,
                           const int offsetX, const int offsetY, const int openCount,
                           const int elapsedSeconds, const double floatingPct, const double floatingUsd)
{
   DdOverlayRender(chartId, dailyPct, totalPct, offsetX, offsetY);
   if(openCount <= 0)
   {
      if(ObjectFind(chartId, "DDH_OPEN") >= 0)
         ObjectDelete(chartId, "DDH_OPEN");
      if(ObjectFind(chartId, "DDH_FLOAT") >= 0)
         ObjectDelete(chartId, "DDH_FLOAT");
      return;
   }
   DdOverlayApplyObject(chartId, "DDH_OPEN", OBJ_LABEL, 1456 + offsetX, 783 + offsetY, 130, 15,
      DdOpenText(openCount, elapsedSeconds, InpTradeOkSec), "", "Segoe UI", 9,
      DdOpenColor(elapsedSeconds, InpTradeOkSec), 0);
   DdOverlayApplyObject(chartId, "DDH_FLOAT", OBJ_LABEL, 1456 + offsetX, 800 + offsetY, 134, 15,
      DdFloatingText(floatingPct, floatingUsd), "", "Segoe UI", 9, DdFloatingColor(floatingUsd), 0);
}

#endif // ABF_DRAWDOWN_OVERLAY_MQH
