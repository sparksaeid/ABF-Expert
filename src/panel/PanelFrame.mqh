// ABF Expert - panel frame state, transforms, sections, hide/show, drag and persistence.
// Covers FR-001/002/003/004/005/006/061 panel behaviors; R-36 baseline is owner-derived.
#ifndef ABF_PANEL_FRAME_MQH
#define ABF_PANEL_FRAME_MQH

#include "PanelLayout.mqh"
#include "PanelControls.mqh"
#include "PanelSections.mqh"
#include "../core/State.mqh"

struct PanelState
{
   int zoom;
   bool hidden;
   int offsetX;
   int offsetY;
   bool collapsed[4];
};

void PanelStateReset(PanelState &state)
{
   state.zoom = 0;
   state.hidden = false;
   state.offsetX = 0;
   state.offsetY = 0;
   for(int i = 0; i < 4; i++)
      state.collapsed[i] = false;
}

int PanelClampZoom(const int level)
{
   // shortcut: enlargement capped at 3 steps (140%) based on live observations 120..140; upgrade when higher levels are captured.
   if(level < -3)
      return -3;
   if(level > 5)
      return 5;
   return level;
}

int PanelZoomWidth(const int level)
{
   int widths[9] = {398, 369, 341, 312, 284, 256, 227, 199, 170};
   return widths[PanelClampZoom(level) + 3];
}

int PanelZoomHeight(const int level)
{
   int heights[9] = {1018, 945, 872, 800, 727, 654, 582, 509, 436};
   return heights[PanelClampZoom(level) + 3];
}

void PanelZoomStep(PanelState &state, const int delta)
{
   state.zoom = PanelClampZoom(state.zoom + delta);
}

bool PanelIsHeaderControl(const string name)
{
   return name == "ABF_OBJ_BTN" || name == "ABF_SHIFTMARK" ||
          name == "ABF_TELEGRAM_TAG" || name == "ABF_TOGGLE_BTN";
}

bool PanelIsDdh(const string name)
{
   return StringFind(name, "DDH_") == 0;
}

bool PanelIsPanelObject(const string name)
{
   return StringFind(name, "PPUI_") == 0 || PanelIsHeaderControl(name);
}

int PanelCollapsedShiftSum(PanelState &state)
{
   int total = 0;
   for(int i = 0; i < 4; i++)
      if(state.collapsed[i])
         total += PanelSectionShift(i);
   return total;
}

bool PanelHasAnyCollapsed(PanelState &state)
{
   for(int i = 0; i < 4; i++)
      if(state.collapsed[i])
         return true;
   return false;
}

// Returns false when the object is removed by hide or section collapse.
bool PanelComputeObject(PanelObject &src, PanelState &state, PanelObject &dst)
{
   PanelCopyObject(src, dst);
   if(PanelIsDdh(src.name))
      return true;
   if(!PanelIsPanelObject(src.name))
      return true;
   bool header = PanelIsHeaderControl(src.name);
   if(state.hidden && !header)
      return false;
   int section = PanelSectionOf(src);
   if(section >= 0 && state.collapsed[section])
      return false;
   if(section < 0 && StringFind(src.name, "PPUI_SEC_") == 0 && StringLen(src.name) == 10)
   {
      int secIndex = (int)StringGetCharacter(src.name, 9) - (int)'0';
      if(secIndex >= 0 && secIndex < 4)
         dst.text = (state.collapsed[secIndex] ? ShortToString(0x25B6) : ShortToString(0x25BC)) +
                    StringSubstr(src.text, 1);
   }
   int shiftY = 0;
   for(int c = 0; c < 4; c++)
      if(state.collapsed[c] && src.y > PanelSectionHeaderY(c) && section != c &&
         !PanelIsSectionHeaderObject(src.name, c))
         shiftY -= PanelSectionShift(c);
   if(src.name == "ABF_SHIFTMARK")
   {
      int chartWidth = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
      double shiftPct = ChartGetDouble(0, CHART_SHIFT_SIZE);
      int shiftX = (chartWidth > 0 && shiftPct > 0.0)
         ? (int)MathRound(chartWidth * (1.0 - shiftPct / 100.0)) : src.x;
      dst.x = shiftX + state.offsetX;
      dst.y = src.y + state.offsetY;
      return true;
   }
   int zoom = PanelClampZoom(state.zoom);
   double sx = zoom != 0 ? (double)PanelZoomWidth(zoom) / 312.0 : 1.0;
   double sy = zoom != 0 ? (double)PanelZoomHeight(zoom) / 800.0 : 1.0;
   int outX = src.x;
   int outY = src.y + shiftY;
   int outW = src.width;
   int outH = src.height;
   int outFont = src.fontsize;
   if(zoom != 0)
   {
      outX = -1 + (int)MathRound((src.x + 1) * sx);
      outY = 8 + (int)MathRound((src.y + shiftY - 8) * sy);
      outW = MathMax(1, (int)MathRound(src.width * sx));
      outH = MathMax(1, (int)MathRound(src.height * sy));
      outFont = MathMax(1, (int)MathRound(src.fontsize * sy));
      if(src.name == "PPUI_BG")
      {
         outW = PanelZoomWidth(zoom);
         if(zoom < 0 || PanelHasAnyCollapsed(state))
            outH = MathMax(1, (int)MathRound((785 - PanelCollapsedShiftSum(state)) * sy));
         else
            outH = PanelZoomHeight(zoom);
      }
   }
   else if(src.name == "PPUI_BG")
      outH = 785 - PanelCollapsedShiftSum(state);
   if(src.name == "ABF_TOGGLE_BTN" && state.hidden)
      dst.text = "SHOW PANEL";
   dst.x = outX + state.offsetX;
   dst.y = outY + state.offsetY;
   dst.width = outW;
   dst.height = outH;
   dst.fontsize = outFont;
   return true;
}

void PanelBuildVisible(PanelObject &base[], PanelState &state, PanelObject &out[])
{
   ArrayResize(out, 0);
   int n = 0;
   for(int i = 0; i < ArraySize(base); i++)
   {
      PanelObject obj;
      if(PanelComputeObject(base[i], state, obj))
      {
         ArrayResize(out, n + 1);
         PanelCopyObject(obj, out[n]);
         n++;
      }
   }
}

void PanelDeletePanelObjects(const long chartId)
{
   PanelDeletePrefix(chartId, "PPUI_");
   PanelDeleteObject(chartId, "ABF_OBJ_BTN");
   PanelDeleteObject(chartId, "ABF_SHIFTMARK");
   PanelDeleteObject(chartId, "ABF_TELEGRAM_TAG");
   PanelDeleteObject(chartId, "ABF_TOGGLE_BTN");
}

bool PanelIsBackgroundObject(const string name)
{
   return name == "PPUI_BG" || name == "PPUI_HEAD" || name == "DDH_BOX" ||
          name == "PPUI_SEP0" || name == "PPUI_SEP1";
}

bool PanelRender(const long chartId, PanelObject &base[], PanelState &state)
{
   bool ok = true;
   for(int pass = 0; pass < 2; pass++)
   {
      for(int i = 0; i < ArraySize(base); i++)
      {
         bool isBg = PanelIsBackgroundObject(base[i].name);
         if((pass == 0) != isBg)
            continue;
         PanelObject obj;
         if(!PanelComputeObject(base[i], state, obj))
         {
            PanelDeleteObject(chartId, base[i].name);
            continue;
         }
         if(PanelIsDdh(base[i].name) && ObjectFind(chartId, base[i].name) >= 0)
            continue; // DDH overlay untouched by panel state changes
         if(!PanelApplyObject(chartId, obj))
            ok = false;
      }
   }
   // Recreate header controls last so backgrounds/stale order never cover OBJECTS/HIDE PANEL.
   for(int i = 0; i < ArraySize(base); i++)
      if(PanelIsHeaderControl(base[i].name))
      {
         PanelObject hdr;
         if(!PanelComputeObject(base[i], state, hdr)) continue;
         PanelDeleteObject(chartId, base[i].name);
         if(!PanelApplyObject(chartId, hdr)) ok = false;
      }
   return ok;
}

void PanelToggleHidden(const long chartId, PanelObject &base[], PanelState &state)
{
   state.hidden = !state.hidden;
   PanelRender(chartId, base, state);
}

void PanelToggleSection(const long chartId, PanelObject &base[], PanelState &state, const int section)
{
   if(section < 0 || section > 3)
      return;
   state.collapsed[section] = !state.collapsed[section];
   PanelRender(chartId, base, state);
}

void PanelCollapseAll(const long chartId, PanelObject &base[], PanelState &state)
{
   for(int i = 0; i < 4; i++)
      state.collapsed[i] = true;
   PanelRender(chartId, base, state);
}

void PanelExpandAll(const long chartId, PanelObject &base[], PanelState &state)
{
   for(int i = 0; i < 4; i++)
      state.collapsed[i] = false;
   PanelRender(chartId, base, state);
}

bool PanelCanStartDrag(const string objectName)
{
   return objectName == "PPUI_TITLE" || objectName == "PPUI_HEAD" ||
          objectName == "ABF_TELEGRAM_TAG";
}

void PanelDragBy(const long chartId, PanelObject &base[], PanelState &state, const int dx, const int dy)
{
   state.offsetX += dx;
   state.offsetY += dy;
   PanelRender(chartId, base, state);
}

void PanelLoadState(const string symbol, const long account, const long magic, PanelState &state)
{
   PanelStateReset(state);
   bool visible = StateGetBool(StatePanelKey(symbol, account, "panelvis"), true);
   state.hidden = !visible;
   string zoomKey = StatePanelKey(symbol, account, "panelzoom");
   state.zoom = PanelClampZoom((int)StateGetLong(zoomKey, 0));
   state.offsetX = (int)StateGetLong(StatePanelKey(symbol, account, "panelx"), 0);
   state.offsetY = (int)StateGetLong(StatePanelKey(symbol, account, "panely"), 0);
   for(int i = 0; i < 4; i++)
      state.collapsed[i] = StateGetBool(StatePanelKey(symbol, account, "sect" + IntegerToString(i)), false);
}

void PanelSaveState(const string symbol, const long account, PanelState &state)
{
   StateSetBool(StatePanelKey(symbol, account, "panelvis"), !state.hidden);
   // Reference baseline keeps ABF_PANELSCALE=90.0000; clone stores zoom in account-scoped panelzoom (Q-011).
   StateSetLong(StatePanelKey(symbol, account, "panelzoom"), state.zoom);
   StateSetLong(StatePanelKey(symbol, account, "panelx"), state.offsetX);
   StateSetLong(StatePanelKey(symbol, account, "panely"), state.offsetY);
   for(int i = 0; i < 4; i++)
      StateSetBool(StatePanelKey(symbol, account, "sect" + IntegerToString(i)), state.collapsed[i]);
}

void PanelInit(const long chartId, const string symbol, const long account, const long magic,
               PanelObject &base[], PanelState &state)
{
   BuildPanelLayout(base);
   PanelLoadState(symbol, account, magic, state);
   PanelRender(chartId, base, state);
}

#endif // ABF_PANEL_FRAME_MQH
