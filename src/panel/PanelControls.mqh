// ABF Expert - panel chart-object rendering helpers (FR-001).
#ifndef ABF_PANEL_CONTROLS_MQH
#define ABF_PANEL_CONTROLS_MQH

#include "PanelLayout.mqh"

ENUM_OBJECT PanelObjectType(const int code)
{
   switch(code)
   {
      case 102: return OBJ_LABEL;
      case 103: return OBJ_BUTTON;
      case 107: return OBJ_EDIT;
      case 110: return OBJ_RECTANGLE_LABEL;
   }
   return (ENUM_OBJECT)(-1);
}

long PanelObjectZOrder(const string name, const ENUM_OBJECT type)
{
   if(name == "ABF_OBJ_BTN" || name == "ABF_TOGGLE_BTN")
      return 100050;
   if(type == OBJ_EDIT)
      return 100001;
   return 100000;
}

void PanelCopyObject(PanelObject &src, PanelObject &dst)
{
   dst.name = src.name;
   dst.type = src.type;
   dst.anchor = src.anchor;
   dst.x = src.x;
   dst.y = src.y;
   dst.width = src.width;
   dst.height = src.height;
   dst.text = src.text;
   dst.tooltip = src.tooltip;
   dst.font = src.font;
   dst.fontsize = src.fontsize;
   dst.textColor = src.textColor;
   dst.bgColor = src.bgColor;
   dst.style = src.style;
   dst.widthPx = src.widthPx;
}

bool PanelApplyObject(const long chartId, PanelObject &obj)
{
   ENUM_OBJECT type = PanelObjectType(obj.type);
   if((int)type < 0)
      return false;
   if(ObjectFind(chartId, obj.name) < 0)
   {
      if(!ObjectCreate(chartId, obj.name, type, 0, 0, 0))
         return false;
   }
   ObjectSetInteger(chartId, obj.name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chartId, obj.name, OBJPROP_XDISTANCE, obj.x);
   ObjectSetInteger(chartId, obj.name, OBJPROP_YDISTANCE, obj.y);
   if(type == OBJ_LABEL)
   {
      ObjectSetInteger(chartId, obj.name, OBJPROP_ANCHOR, obj.anchor);
      ObjectSetString(chartId, obj.name, OBJPROP_FONT, obj.font);
      ObjectSetInteger(chartId, obj.name, OBJPROP_FONTSIZE, obj.fontsize);
   }
   else
   {
      ObjectSetInteger(chartId, obj.name, OBJPROP_XSIZE, obj.width);
      ObjectSetInteger(chartId, obj.name, OBJPROP_YSIZE, obj.height);
      ObjectSetInteger(chartId, obj.name, OBJPROP_BGCOLOR, obj.bgColor);
      ObjectSetString(chartId, obj.name, OBJPROP_FONT, obj.font);
      ObjectSetInteger(chartId, obj.name, OBJPROP_FONTSIZE, obj.fontsize);
   }
   ObjectSetInteger(chartId, obj.name, OBJPROP_COLOR, obj.textColor);
   ObjectSetInteger(chartId, obj.name, OBJPROP_STYLE, obj.style);
   ObjectSetInteger(chartId, obj.name, OBJPROP_WIDTH, obj.widthPx);
   ObjectSetString(chartId, obj.name, OBJPROP_TEXT, obj.text);
   ObjectSetString(chartId, obj.name, OBJPROP_TOOLTIP, obj.tooltip);
   // Live reference flat control borders: uniform 4997180 (#3C404C), no MT5 default 3D bevel.
   if(type == OBJ_BUTTON || type == OBJ_EDIT)
      ObjectSetInteger(chartId, obj.name, OBJPROP_BORDER_COLOR, 4997180);
   if(type == OBJ_RECTANGLE_LABEL)
      ObjectSetInteger(chartId, obj.name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   if(type == OBJ_BUTTON)
      ObjectSetInteger(chartId, obj.name, OBJPROP_STATE, false);
   ObjectSetInteger(chartId, obj.name, OBJPROP_ZORDER, PanelObjectZOrder(obj.name, type));
   return true;
}

bool PanelRenderObjects(const long chartId, PanelObject &objects[])
{
   bool ok = true;
   for(int i = 0; i < ArraySize(objects); i++)
   {
      if(!PanelApplyObject(chartId, objects[i]))
         ok = false;
   }
   return ok;
}

void PanelDeleteObject(const long chartId, const string name)
{
   if(ObjectFind(chartId, name) >= 0)
      ObjectDelete(chartId, name);
}

void PanelDeletePrefix(const long chartId, const string prefix)
{
   for(int i = ObjectsTotal(chartId) - 1; i >= 0; i--)
   {
      string name = ObjectName(chartId, i);
      if(StringFind(name, prefix) == 0)
         ObjectDelete(chartId, name);
   }
}

void PanelSetButtonActiveColor(const long chartId, const string name, const bool active)
{
   if(ObjectFind(chartId, name) >= 0)
   {
      ObjectSetInteger(chartId, name, OBJPROP_BGCOLOR, active ? 7457838 : 4471351);
      ObjectSetInteger(chartId, name, OBJPROP_COLOR, active ? 0 : 12828350);
      ObjectSetInteger(chartId, name, OBJPROP_STATE, active ? 1 : 0);
   }
}

#endif // ABF_PANEL_CONTROLS_MQH
