// ABF Expert - KEYS toggle, hotkey mapping, tested modifier matrix and repeat behavior (FR-057).
#ifndef ABF_HOTKEYS_MQH
#define ABF_HOTKEYS_MQH

#include "../core/Inputs.mqh"

string HotkeyActionForKey(const string key)
{
   if(key == "B") return "P.BUY";
   if(key == "S") return "P.SELL";
   if(key == "M") return "MARKET";
   if(key == "D") return "DIR";
   if(key == "E") return "SET";
   if(key == "1") return "CLOSE 25%";
   if(key == "2") return "CLOSE 50%";
   if(key == "3") return "CLOSE 75%";
   if(key == "4") return "CLOSE 100%";
   if(key == "R") return "RISK FREE";
   if(key == "T") return "TRAIL STOP";
   if(key == "P") return "PROFIT TRAIL";
   if(key == "A") return "AUTO CLOSE";
   if(key == "Q") return "SCALP DRAG";
   if(key == "C") return "CANCEL";
   if(key == "W") return "CLOSE PROFIT";
   if(key == "L") return "CLOSE LOSS";
   return "";
}

string HotkeyConfigActionAt(const int index)
{
   string actions[17] = {"P.BUY", "P.SELL", "MARKET", "DIR", "SET", "CLOSE 25%",
                         "CLOSE 50%", "CLOSE 75%", "CLOSE 100%", "RISK FREE", "TRAIL STOP",
                         "PROFIT TRAIL", "AUTO CLOSE", "SCALP DRAG", "CANCEL",
                         "CLOSE PROFIT", "CLOSE LOSS"};
   if(index < 0 || index >= 17)
      return "";
   return actions[index];
}

string HotkeyTrimText(const string text)
{
   int a = 0;
   int b = StringLen(text);
   while(a < b && StringGetCharacter(text, a) == ' ')
      a++;
   while(b > a && StringGetCharacter(text, b - 1) == ' ')
      b--;
   return StringSubstr(text, a, b - a);
}

string HotkeyKeyForActionConfig(const string action, const string csv)
{
   string parts[];
   int count = StringSplit(csv, (ushort)StringGetCharacter(",", 0), parts);
   if(count <= 0)
      return "";
   for(int i = 0; i < count && i < 17; i++)
   {
      if(HotkeyConfigActionAt(i) != action)
         continue;
      string key = HotkeyTrimText(parts[i]);
      StringToUpper(key);
      return key;
   }
   return "";
}

string HotkeyActionForKeyConfig(const string key, const string csv)
{
   string normalized = key;
   StringToUpper(normalized);
   for(int i = 0; i < 17; i++)
   {
      string action = HotkeyConfigActionAt(i);
      string mapped = HotkeyKeyForActionConfig(action, csv);
      if(mapped != "" && mapped == normalized)
         return action;
   }
   return "";
}

bool HotkeyShouldActivateConfig(const bool keysOn, const string key, const bool ctrl, const bool shift,
                                const bool alt, const int inpHotkeyMod, const string csv)
{
   if(!keysOn)
      return false;
   if(HotkeyActionForKeyConfig(key, csv) == "")
      return false;
   return HotkeyModifierAllows(inpHotkeyMod, ctrl, shift, alt);
}

// R-31 tested set: 0 disabled; 1 Ctrl+Shift; 2 Alt; {3,4,5,6,7,8,16,17,31} unmodified only.
bool HotkeyModifierIsTestedUnmodifiedOnly(const int mod)
{
   return mod == 3 || mod == 4 || mod == 5 || mod == 6 || mod == 7 || mod == 8 ||
          mod == 16 || mod == 17 || mod == 31;
}

bool HotkeyModifierAllows(const int inpHotkeyMod, const bool ctrl, const bool shift, const bool alt)
{
   if(inpHotkeyMod == 0)
      return false;
   if(inpHotkeyMod == 1)
      return ctrl && shift && !alt;
   if(inpHotkeyMod == 2)
      return alt && !ctrl && !shift;
   if(HotkeyModifierIsTestedUnmodifiedOnly(inpHotkeyMod))
      return !ctrl && !shift && !alt;
   return false; // untested values remain unclaimed (FR-057)
}

// Every WM_KEYDOWN activates including auto-repeat; repeat count is ignored.
bool HotkeyShouldActivate(const bool keysOn, const string key, const bool ctrl, const bool shift,
                          const bool alt, const int inpHotkeyMod)
{
   if(!keysOn)
      return false;
   if(HotkeyActionForKey(key) == "")
      return false;
   return HotkeyModifierAllows(inpHotkeyMod, ctrl, shift, alt);
}

bool HotkeyRepeatActivates(const int repeatCount)
{
   return true;
}

long HotkeyKeysButtonColor(const bool keysOn)
{
   return keysOn ? 7457838 : 4471351;
}

string HotkeyKeysTooltip(const bool keysOn)
{
   // Preserve the reference shortcut-list tooltip (captures truncate after 167 chars).
   string tip = "Keyboard shortcuts: OFF (click to switch ON)\nShortcuts:\n  P.BUY  =  B\n  P.SELL  =  S\n  MARKET  =  M\n  BUY/SELL  =  D\n  SET  =  E\n  CLOSE 25%  =  1\n  CLOSE 50% ";
   if(keysOn)
      StringReplace(tip, "OFF (click to switch ON)", "ON (click to switch OFF)");
   return tip;
}

#endif // ABF_HOTKEYS_MQH
