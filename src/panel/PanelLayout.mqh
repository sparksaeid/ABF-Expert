// ABF Expert - post-license panel layout table (FR-001, D-03/D-13, R-36 owner layout ADR).
// Derived fixture: 139 surviving static panel + DD objects from R-36-panel-post-license-layout.tsv.
// This table is owner-decision-derived, not reference-observed post-removal behavior.
#ifndef ABF_PANEL_LAYOUT_MQH
#define ABF_PANEL_LAYOUT_MQH

#include "../core/Inputs.mqh"
#include "../tools/ToolBase.mqh"

struct PanelObject
{
   string name;
   int type;
   int anchor;
   int x;
   int y;
   int width;
   int height;
   string text;
   string tooltip;
   string font;
   int fontsize;
   long textColor;
   long bgColor;
   int style;
   int widthPx;
};

int PanelLayoutCount()
{
   return 139;
}

void AddPanelObject(PanelObject &objects[], int index, string name, int type, int anchor,
                    int x, int y, int width, int height, string text, string tooltip,
                    string font, int fontsize, long textColor, long bgColor, int style, int widthPx)
{
   objects[index].name = name;
   objects[index].type = type;
   objects[index].anchor = anchor;
   objects[index].x = x;
   objects[index].y = y;
   objects[index].width = width;
   objects[index].height = height;
   objects[index].text = text;
   objects[index].tooltip = tooltip;
   objects[index].font = font;
   objects[index].fontsize = fontsize;
   objects[index].textColor = textColor;
   objects[index].bgColor = bgColor;
   objects[index].style = style;
   objects[index].widthPx = widthPx;
}

void PanelApplyTfStyle(PanelObject &objects[]);
void PanelApplySubButtonLabels(PanelObject &objects[])
{
   string labels[];
   ToolSubButtonLabels((ENUM_TIMEFRAMES)Period(), labels);
   string prefixes[5] = {"PPUI_BTN_TLH", "PPUI_BTN_EMAH", "PPUI_BTN_FIBH",
                         "PPUI_BTN_POCH", "PPUI_BTN_TFC"};
   for(int k = 0; k < ArraySize(objects); k++)
   {
      for(int p = 0; p < 5; p++)
      {
         int len = StringLen(prefixes[p]);
         if(StringLen(objects[k].name) != len + 1 ||
            StringFind(objects[k].name, prefixes[p]) != 0)
            continue;
         int idx = (int)StringGetCharacter(objects[k].name, len) - (int)'0';
         if(idx >= 0 && idx < 4)
            objects[k].text = labels[idx];
      }
   }
}
void BuildPanelLayout(PanelObject &objects[])
{
   ArrayResize(objects, 139);
   AddPanelObject(objects, 0, "ABF_OBJ_BTN", 103, 0, 175, 10, 66, 24, "OBJECTS", "Show / hide ALL chart objects of the chart tools at once (FVG, IFVG, BOS, CHOCH, key levels, order blocks, supply/demand, sessions, session-close lines, news, ", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 1, "ABF_SHIFTMARK", 102, 7, 1075, 10, 16, 18, "▼", "Chart shift: drag MetaTrader's handle just above this triangle", "Arial", 12, 39167, 0, 0, 1);
   AddPanelObject(objects, 2, "ABF_TELEGRAM_TAG", 102, 6, 10, 22, 120, 13, "Telegram: @abf_expert", "ABF Expert - https://t.me/abf_expert", "Segoe UI Semibold", 8, 6905434, 0, 0, 1);
   AddPanelObject(objects, 3, "ABF_TOGGLE_BTN", 103, 0, 245, 10, 66, 24, "HIDE PANEL", "", "Segoe UI", 8, 0, 7457838, 0, 1);
   AddPanelObject(objects, 4, "DDH_BOX", 110, 0, 1442, 819, 170, 62, "", "Drag with the mouse to move this box (and the lines above it) anywhere on the chart", "", 0, 4997180, 2169368, 0, 1);
   AddPanelObject(objects, 5, "DDH_DAILY", 102, 0, 1456, 829, 99, 15, "Daily DD:  +0.00%", "", "Segoe UI Semibold", 9, 7457838, 0, 0, 1);
   AddPanelObject(objects, 6, "DDH_GRIP", 102, 0, 1594, 823, 6, 15, "::", "", "Segoe UI Semibold", 9, 12828350, 0, 0, 1);
   AddPanelObject(objects, 7, "DDH_TOTAL", 102, 0, 1456, 853, 94, 15, "Total DD:  -9.97%", "", "Segoe UI Semibold", 9, 3951847, 0, 0, 1);
   AddPanelObject(objects, 8, "PPUI_BG", 110, 0, -1, 8, 312, 785, "", "", "", 0, 4997180, 1446160, 0, 1);
   AddPanelObject(objects, 9, "PPUI_BTN_APARTIAL", 103, 0, 100, 297, 77, 22, "AUTO CLOSE", "Auto close ON / OFF: at every R level below the final TP (1R, 2R ...) the % in the box is closed; at the same time the stop of what is left moves to the level ", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 10, "PPUI_BTN_AUTOCLOSE", 103, 0, 10, 444, 128, 22, "AUTO-CLOSE DD", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 11, "PPUI_BTN_BOS", 103, 0, 155, 617, 68, 22, "BOS", "Break Of Structure: price CLOSES beyond the last real swing high (uptrend) / swing low (downtrend) - the trend continues", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 12, "PPUI_BTN_CANCELP", 103, 0, 10, 194, 69, 24, "CANCEL", "CANCEL: deletes ALL pending orders of this EA on this symbol.\nShortcut: C   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 0, 36095, 0, 1);
   AddPanelObject(objects, 13, "PPUI_BTN_CHOCH", 103, 0, 228, 617, 68, 22, "CHOCH", "Change Of Character: price CLOSES beyond the PROTECTED low (uptrend) / protected high (downtrend) - the trend is changing", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 14, "PPUI_BTN_CLOSE100", 103, 0, 225, 248, 68, 22, "100%", "Close 100% of the open position(s) of this symbol.\nShortcut: 4   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 16777215, 3951847, 0, 1);
   AddPanelObject(objects, 15, "PPUI_BTN_CLOSE25", 103, 0, 10, 248, 68, 22, "25%", "Close 25% of the open position(s) of this symbol.\nShortcut: 1   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 16, "PPUI_BTN_CLOSE50", 103, 0, 82, 248, 68, 22, "50%", "Close 50% of the open position(s) of this symbol.\nShortcut: 2   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 17, "PPUI_BTN_CLOSE75", 103, 0, 153, 248, 68, 22, "75%", "Close 75% of the open position(s) of this symbol.\nShortcut: 3   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 18, "PPUI_BTN_CLOSELOSS", 103, 0, 154, 272, 142, 22, "CLOSE LOSS", "CLOSE LOSS: closes ONLY the positions that are in loss right now.\nShortcut: L   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 16777215, 3951847, 0, 1);
   AddPanelObject(objects, 19, "PPUI_BTN_CLOSEWIN", 103, 0, 10, 272, 140, 22, "CLOSE PROFIT", "CLOSE PROFIT: closes ONLY the positions that are in profit right now.\nShortcut: W   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 0, 7457838, 0, 1);
   AddPanelObject(objects, 20, "PPUI_BTN_CTIMER", 103, 0, 154, 665, 142, 22, "CANDLE TIMER", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 21, "PPUI_BTN_DIR", 103, 0, 228, 169, 68, 22, "SELL", "Direction of the market order: BUY / SELL.\nShortcut: D   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 16777215, 3951847, 0, 1);
   AddPanelObject(objects, 22, "PPUI_BTN_EMA", 103, 0, 10, 520, 92, 22, "EMA", "EMA lines of the CURRENT timeframe. A small movable box with the EMA numbers appears on the chart (the numbers are set in the EA inputs).", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 23, "PPUI_BTN_EMAH0", 103, 0, 107, 520, 44, 22, "M5", "EMA lines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 24, "PPUI_BTN_EMAH1", 103, 0, 155, 520, 44, 22, "M15", "EMA lines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 25, "PPUI_BTN_EMAH2", 103, 0, 204, 520, 44, 22, "M30", "EMA lines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 26, "PPUI_BTN_EMAH3", 103, 0, 252, 520, 44, 22, "H1", "EMA lines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 27, "PPUI_BTN_FIBH0", 103, 0, 107, 544, 44, 22, "M5", "Fibonacci + golden zone of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 28, "PPUI_BTN_FIBH1", 103, 0, 155, 544, 44, 22, "M15", "Fibonacci + golden zone of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 29, "PPUI_BTN_FIBH2", 103, 0, 204, 544, 44, 22, "M30", "Fibonacci + golden zone of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 30, "PPUI_BTN_FIBH3", 103, 0, 252, 544, 44, 22, "H1", "Fibonacci + golden zone of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 31, "PPUI_BTN_FIBO", 103, 0, 10, 544, 92, 22, "FIBO", "Fibonacci levels + GOLDEN ZONE on the last swing of the CURRENT timeframe.", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 32, "PPUI_BTN_FREE", 103, 0, 143, 738, 20, 22, "=", "FREE SCROLL: switches Scale fix ON with the Fixed maximum / Fixed minimum from the EA inputs (6000 / 1), the same as doing it by hand in the chart properties. ", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 33, "PPUI_BTN_FVG", 103, 0, 10, 617, 68, 22, "FVG", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 34, "PPUI_BTN_ICHI", 103, 0, 204, 689, 92, 22, "ICHIMOKU", "Ichimoku on the chart: ON / OFF. Which parts are drawn (Tenkan, Kijun, cloud, span lines, Chikou), the periods and the colours are in the EA inputs.", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 35, "PPUI_BTN_IFVG", 103, 0, 83, 617, 68, 22, "IFVG", "Inverse Fair Value Gap: a gap that price closed through, now acting as the opposite support / resistance", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 36, "PPUI_BTN_KEYS", 103, 0, 173, 764, 26, 17, "⌨", "Keyboard shortcuts: OFF (click to switch ON)\nShortcuts:\n  P.BUY  =  B\n  P.SELL  =  S\n  MARKET  =  M\n  BUY/SELL  =  D\n  SET  =  E\n  CLOSE 25%  =  1\n  CLOSE 50% ", "Segoe UI Symbol", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 37, "PPUI_BTN_LEVELS", 103, 0, 10, 714, 140, 22, "KEY LEVELS", "Previous day / week / month high-low and the last Asia / London / NY session high-low", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 38, "PPUI_BTN_LOT", 103, 0, 10, 72, 59, 22, "LOT", "", "Segoe UI", 9, 0, 7457838, 0, 1);
   AddPanelObject(objects, 39, "PPUI_BTN_MARKET", 103, 0, 155, 169, 68, 22, "MARKET", "Market order: SL / TP lines around the live price. Then press SET.\nShortcut: M   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 16777215, 16750848, 0, 1);
   AddPanelObject(objects, 40, "PPUI_BTN_NEWS", 103, 0, 10, 689, 92, 22, "FF NEWS", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 41, "PPUI_BTN_OB", 103, 0, 10, 641, 140, 22, "ORDER BLOCK", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 42, "PPUI_BTN_PBUY", 103, 0, 10, 169, 68, 22, "P.BUY", "Pending BUY: shows the entry / SL / TP lines. Drag or type them, then press SET.\nShortcut: B   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 43, "PPUI_BTN_PCT", 103, 0, 74, 72, 59, 22, "% RISK", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 44, "PPUI_BTN_PLIMIT", 103, 0, 152, 420, 68, 22, "PROFIT LIMIT", "", "Segoe UI", 8, 0, 7457838, 0, 1);
   AddPanelObject(objects, 45, "PPUI_BTN_POC", 103, 0, 10, 568, 92, 22, "POC", "POC (point of control): the price level with the most volume in the last candles of the CURRENT timeframe. The profile length and the number of price levels ar", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 46, "PPUI_BTN_POCH0", 103, 0, 107, 568, 44, 22, "M5", "POC of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 47, "PPUI_BTN_POCH1", 103, 0, 155, 568, 44, 22, "M15", "POC of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 48, "PPUI_BTN_POCH2", 103, 0, 204, 568, 44, 22, "M30", "POC of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 49, "PPUI_BTN_POCH3", 103, 0, 252, 568, 44, 22, "H1", "POC of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 50, "PPUI_BTN_PSELL", 103, 0, 83, 169, 68, 22, "P.SELL", "Pending SELL: shows the entry / SL / TP lines. Drag or type them, then press SET.\nShortcut: S   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 51, "PPUI_BTN_PTRAIL", 103, 0, 152, 321, 68, 22, "PROFIT TRAIL", "Profit trail ON / OFF (starts after the profit in the box).\nShortcut: P   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 52, "PPUI_BTN_RISKFREE", 103, 0, 10, 297, 86, 22, "RISK FREE", "Move the SL of the open trades to a spread-safe break-even.\nShortcut: R   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 9, 0, 508415, 0, 1);
   AddPanelObject(objects, 53, "PPUI_BTN_RISKGUARD", 103, 0, 10, 420, 66, 22, "RISK GUARD", "", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 54, "PPUI_BTN_RSIDIV", 103, 0, 154, 641, 142, 22, "RSI 3-PUSH DIV", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 55, "PPUI_BTN_SCALP", 103, 0, 10, 125, 136, 22, "SCALP DRAG", "SCALP DRAG ON / OFF: press on the chart = entry, drag, release = stop loss, TP = the RR box. One drag = one trade, then it switches OFF. Esc = cancel a drag.\nS", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 56, "PPUI_BTN_SESSIONS", 103, 0, 154, 714, 142, 22, "SESSIONS", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 57, "PPUI_BTN_SET", 103, 0, 84, 194, 212, 24, "SET (place order from lines)", "Place the order from the lines (entry, SL, TP, lot size).\nShortcut: E   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 10, 16777215, 16750848, 0, 1);
   AddPanelObject(objects, 58, "PPUI_BTN_SHOT", 103, 0, 107, 689, 92, 22, "SCREENSHOT", "ON: a screenshot of the chart is saved at every trade ENTRY and EXIT, for your journal.\nFolder (inside MQL5\\Files): ABF_Journal", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 59, "PPUI_BTN_SOUND", 103, 0, 144, 764, 26, 17, "🔊", "Robot voice ON (green) / OFF (grey = silent)", "Segoe UI Emoji", 8, 0, 7457838, 0, 1);
   AddPanelObject(objects, 60, "PPUI_BTN_TFC0", 103, 0, 107, 593, 44, 22, "M5", "The candles of this higher timeframe drawn over the chart (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 61, "PPUI_BTN_TFC1", 103, 0, 155, 593, 44, 22, "M15", "The candles of this higher timeframe drawn over the chart (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 62, "PPUI_BTN_TFC2", 103, 0, 204, 593, 44, 22, "M30", "The candles of this higher timeframe drawn over the chart (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 63, "PPUI_BTN_TFC3", 103, 0, 252, 593, 44, 22, "H1", "The candles of this higher timeframe drawn over the chart (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 64, "PPUI_BTN_TLH0", 103, 0, 107, 496, 44, 22, "M5", "Show the trendlines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 65, "PPUI_BTN_TLH1", 103, 0, 155, 496, 44, 22, "M15", "Show the trendlines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 66, "PPUI_BTN_TLH2", 103, 0, 204, 496, 44, 22, "M30", "Show the trendlines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 67, "PPUI_BTN_TLH3", 103, 0, 252, 496, 44, 22, "H1", "Show the trendlines of this higher timeframe (independent of the others)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 68, "PPUI_BTN_TLINES", 103, 0, 10, 496, 92, 22, "TRENDLINES", "Automatic trendlines (resistance through swing highs, support through swing lows) on the CURRENT timeframe.", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 69, "PPUI_BTN_TRAIL", 103, 0, 10, 321, 66, 22, "TRAIL STOP", "Trailing stop ON / OFF (the distance is in the box).\nShortcut: T   (keyboard shortcuts are OFF - click the keyboard button)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 70, "PPUI_BTN_TVDARK", 103, 0, 10, 738, 131, 22, "TV DARK THEME", "TradingView dark chart theme", "Segoe UI", 9, 16777215, 11544476, 0, 1);
   AddPanelObject(objects, 71, "PPUI_BTN_TVLIGHT", 103, 0, 165, 738, 131, 22, "TV LIGHT THEME", "TradingView light chart theme (lines, bands and texts switch to light-friendly colors)", "Segoe UI", 9, 16777215, 11544476, 0, 1);
   AddPanelObject(objects, 72, "PPUI_BTN_USD", 103, 0, 138, 72, 59, 22, "$ RISK", "", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 73, "PPUI_BTN_ZM", 103, 0, 118, 10, 24, 24, "-", "Make the whole panel smaller", "Segoe UI", 11, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 74, "PPUI_BTN_ZONES", 103, 0, 10, 665, 140, 22, "SUPPLY/DEMAND", "Mother-candle zones on this timeframe and ALL higher ones: a strong candle, then an opposite-color candle fully inside it (grade A) or slightly out of it (grad", "Segoe UI", 9, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 75, "PPUI_BTN_ZP", 103, 0, 144, 10, 24, 24, "+", "Make the whole panel bigger", "Segoe UI", 11, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 76, "PPUI_EDIT_APARTIAL", 107, 0, 200, 297, 77, 22, "45", "Auto close: the % of the position closed at EVERY R level (1R, 2R ...) below the final TP; the stop of the rest follows (1R -> break-even, 2R -> 1R ...)", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 77, "PPUI_EDIT_AUTOCLOSE", 107, 0, 161, 444, 117, 22, "4.8", "Allowed daily loss (%). When reached: everything is closed and no new trade can be opened until the next day.", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 78, "PPUI_EDIT_DD_DAILY", 107, 0, 108, 396, 37, 22, "5.0", "", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 79, "PPUI_EDIT_DD_MAX", 107, 0, 233, 396, 37, 22, "12.0", "", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 80, "PPUI_EDIT_INITBAL", 107, 0, 148, 373, 130, 22, "<runtime_initial_balance>", "", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 81, "PPUI_EDIT_PLIMIT", 107, 0, 241, 420, 33, 22, "0.5", "Allowed daily PROFIT (%). When reached: everything is closed and no new trade can be opened until the next day.", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 82, "PPUI_EDIT_PTRAIL", 107, 0, 241, 321, 33, 22, "300", "Profit trail: start after this profit (points)", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 83, "PPUI_EDIT_QR", 107, 0, 194, 125, 84, 22, "2.0", "SCALP DRAG: take profit in R (2 = the TP is 2 x the distance between the entry and the stop)", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 84, "PPUI_EDIT_RISKPCT", 107, 0, 97, 420, 33, 22, "3.0", "Risk Guard: when the TOTAL floating loss of the open trades (or a single trade) reaches this % of the balance, the trades are closed", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 85, "PPUI_EDIT_SIZE", 107, 0, 220, 72, 57, 22, "0.01", "Lot size / % risk / $ risk (depends on the selected mode)", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 86, "PPUI_EDIT_SL", 107, 0, 53, 96, 70, 22, "100", "", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 87, "PPUI_EDIT_TP", 107, 0, 194, 96, 84, 22, "1000", "", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 88, "PPUI_EDIT_TRAIL", 107, 0, 97, 321, 33, 22, "150", "Trailing stop distance (points)", "Segoe UI", 9, 0, 16777215, 0, 1);
   AddPanelObject(objects, 89, "PPUI_FOOT", 102, 0, 10, 766, 136, 13, "XAUUSD_l  |  Magic 990012", "", "Segoe UI", 8, 10195084, 0, 0, 1);
   AddPanelObject(objects, 90, "PPUI_HEAD", 110, 0, -1, 8, 312, 29, "", "", "", 0, 4997180, 2169368, 0, 1);
   AddPanelObject(objects, 91, "PPUI_L2A", 102, 0, 10, 100, 15, 15, "SL:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 92, "PPUI_L2B", 102, 0, 151, 100, 16, 15, "TP:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 93, "PPUI_L3", 102, 0, 10, 151, 218, 15, "ORDER ENTRY   (drag the lines, then SET)", "", "Segoe UI Semibold", 9, 10195084, 0, 0, 1);
   AddPanelObject(objects, 94, "PPUI_L6A", 102, 0, 10, 399, 69, 15, "Daily limit %:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 95, "PPUI_L6B", 102, 0, 171, 399, 39, 15, "Max %:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 96, "PPUI_L6C", 102, 0, 10, 376, 76, 15, "Initial balance:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 97, "PPUI_L_QR", 102, 0, 151, 128, 17, 15, "RR:", "", "Segoe UI", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 98, "PPUI_L_TFC", 102, 0, 14, 596, 51, 15, "CANDLES", "", "Segoe UI", 9, 10195084, 0, 0, 1);
   AddPanelObject(objects, 99, "PPUI_SECB_0", 103, 0, 10, 49, 286, 21, "", "Click to expand / collapse this section", "Segoe UI", 9, 14802140, 2169368, 0, 1);
   AddPanelObject(objects, 100, "PPUI_SECB_1", 103, 0, 10, 225, 286, 21, "", "Click to expand / collapse this section", "Segoe UI", 9, 14802140, 2169368, 0, 1);
   AddPanelObject(objects, 101, "PPUI_SECB_2", 103, 0, 10, 349, 286, 21, "", "Click to expand / collapse this section", "Segoe UI", 9, 14802140, 2169368, 0, 1);
   AddPanelObject(objects, 102, "PPUI_SECB_3", 103, 0, 10, 473, 286, 21, "", "Click to expand / collapse this section", "Segoe UI", 9, 14802140, 2169368, 0, 1);
   AddPanelObject(objects, 103, "PPUI_SECX_CLOSE", 103, 0, 252, 764, 44, 17, "- ALL", "Collapse every section (only the headers stay)", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 104, "PPUI_SECX_OPEN", 103, 0, 206, 764, 44, 17, "+ ALL", "Expand every section", "Segoe UI", 8, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 105, "PPUI_SEC_0", 102, 0, 17, 52, 177, 15, "▼  SIZE + SL/TP + ORDER ENTRY", "Click to expand / collapse this section", "Segoe UI Semibold", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 106, "PPUI_SEC_1", 102, 0, 17, 228, 80, 15, "▼  TRADE EXIT", "Click to expand / collapse this section", "Segoe UI Semibold", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 107, "PPUI_SEC_2", 102, 0, 17, 353, 165, 15, "▼  DRAWDOWN PROTECTION", "Click to expand / collapse this section", "Segoe UI Semibold", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 108, "PPUI_SEC_3", 102, 0, 17, 476, 95, 15, "▼  CHART TOOLS", "Click to expand / collapse this section", "Segoe UI Semibold", 9, 14802140, 0, 0, 1);
   AddPanelObject(objects, 109, "PPUI_SEP0", 110, 0, 10, 45, 286, 1, "", "", "", 0, 4997180, 4997180, 0, 1);
   AddPanelObject(objects, 110, "PPUI_SEP1", 110, 0, 10, 121, 286, 1, "", "", "", 0, 4997180, 4997180, 0, 1);
   AddPanelObject(objects, 111, "PPUI_SPREAD", 102, 0, 206, 42, 31, 15, "42 pts", "", "Segoe UI", 9, 10195084, 0, 0, 1);
   AddPanelObject(objects, 112, "PPUI_STP_AC_M", 103, 0, 142, 444, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 113, "PPUI_STP_AC_P", 103, 0, 280, 444, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 114, "PPUI_STP_AP_M", 103, 0, 182, 297, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 115, "PPUI_STP_AP_P", 103, 0, 280, 297, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 116, "PPUI_STP_BAL_M", 103, 0, 129, 373, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 117, "PPUI_STP_BAL_P", 103, 0, 280, 373, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 118, "PPUI_STP_DDD_M", 103, 0, 89, 396, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 119, "PPUI_STP_DDD_P", 103, 0, 148, 396, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 120, "PPUI_STP_DDM_M", 103, 0, 215, 396, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 121, "PPUI_STP_DDM_P", 103, 0, 273, 396, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 122, "PPUI_STP_PL_M", 103, 0, 222, 420, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 123, "PPUI_STP_PL_P", 103, 0, 276, 420, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 124, "PPUI_STP_PTRAIL_M", 103, 0, 222, 321, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 125, "PPUI_STP_PTRAIL_P", 103, 0, 276, 321, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 126, "PPUI_STP_QR_M", 103, 0, 175, 125, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 127, "PPUI_STP_QR_P", 103, 0, 280, 125, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 128, "PPUI_STP_RISK_M", 103, 0, 78, 420, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 129, "PPUI_STP_RISK_P", 103, 0, 132, 420, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 130, "PPUI_STP_SIZE_M", 103, 0, 201, 72, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 131, "PPUI_STP_SIZE_P", 103, 0, 280, 72, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 132, "PPUI_STP_SL_M", 103, 0, 34, 96, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 133, "PPUI_STP_SL_P", 103, 0, 126, 96, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 134, "PPUI_STP_TP_M", 103, 0, 175, 96, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 135, "PPUI_STP_TP_P", 103, 0, 280, 96, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 136, "PPUI_STP_TRAIL_M", 103, 0, 78, 321, 17, 22, "-", "Decrease", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 137, "PPUI_STP_TRAIL_P", 103, 0, 132, 321, 17, 22, "+", "Increase", "Segoe UI", 10, 12828350, 4471351, 0, 1);
   AddPanelObject(objects, 138, "PPUI_TITLE", 102, 0, 10, 16, 87, 21, "ABF EXPERT", "", "Segoe UI Semibold", 12, 1688816, 0, 0, 1);
   if(!InpIconButtons)
   {
      objects[36].text = "KEYS";
      objects[36].font = "Segoe UI";
      objects[59].text = "SOUND";
      objects[59].font = "Segoe UI";
   }
   PanelApplyTfStyle(objects);
   PanelApplySubButtonLabels(objects);
}

// R-31/R-32: InpTFStyle=0/2 replaces the TFC row with TF0..4 vertical-close toggles (TF0/TF1 active).
void PanelApplyTfStyle(PanelObject &objects[])
{
   if(InpTFStyle == 1)
      return;
   string oldNames[5] = {"PPUI_L_TFC", "PPUI_BTN_TFC0", "PPUI_BTN_TFC1", "PPUI_BTN_TFC2", "PPUI_BTN_TFC3"};
   string newNames[5] = {"PPUI_BTN_TF0", "PPUI_BTN_TF1", "PPUI_BTN_TF2", "PPUI_BTN_TF3", "PPUI_BTN_TF4"};
   string texts[5] = {"M5", "M15", "M30", "H1", "H4"};
   int xs[5] = {10, 65, 120, 175, 230};
   string tips[5] = {"A vertical line at the close of every M5 candle",
                     "A vertical line at the close of every M15 candle",
                     "A vertical line at the close of every M30 candle",
                     "A vertical line at the close of every H1 candle",
                     "A vertical line at the close of every H4 candle"};
   for(int k = 0; k < ArraySize(objects); k++)
   {
      for(int i = 0; i < 5; i++)
      {
         if(objects[k].name != oldNames[i])
            continue;
         objects[k].name = newNames[i];
         objects[k].type = 103;
         objects[k].anchor = 0;
         objects[k].x = xs[i];
         objects[k].y = 593;
         objects[k].width = 53;
         objects[k].height = 22;
         objects[k].text = texts[i];
         objects[k].tooltip = tips[i];
         objects[k].font = "Segoe UI";
         objects[k].fontsize = 8;
         objects[k].textColor = i < 2 ? 0 : 12828350;
         objects[k].bgColor = i < 2 ? 7457838 : 4471351;
         objects[k].style = 0;
         objects[k].widthPx = 1;
      }
   }
}

#endif // ABF_PANEL_LAYOUT_MQH
