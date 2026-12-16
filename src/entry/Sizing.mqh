// ABF Expert - sizing mode formulas, raw edit handling and steppers (FR-007).
#ifndef ABF_SIZING_MQH
#define ABF_SIZING_MQH

#include "../core/Inputs.mqh"
#include "../core/MoneyMath.mqh"

enum ENUM_ABF_SIZE_MODE
{
   ABF_SIZE_LOT = 0,
   ABF_SIZE_PCT = 1,
   ABF_SIZE_USD = 2
};

string SizingModeLabel(const int mode)
{
   switch(mode)
   {
      case ABF_SIZE_LOT: return "LOT";
      case ABF_SIZE_PCT: return "% RISK";
      case ABF_SIZE_USD: return "$ RISK";
   }
   return "LOT";
}

// Typed edit text is displayed verbatim; no entry-time filtering or journal/Alert.
string SizingRawTextDisplay(const string rawText)
{
   return rawText;
}

bool SizingIsNumericText(const string rawText)
{
   int digits = 0;
   int dots = 0;
   int len = StringLen(rawText);
   for(int i = 0; i < len; i++)
   {
      ushort ch = StringGetCharacter(rawText, i);
      if(ch >= '0' && ch <= '9')
         digits++;
      else if(ch == '.')
         dots++;
      else if(ch == '-' || ch == '+' || ch == ' ')
         continue;
      else
         return false;
   }
   return digits > 0 && dots <= 1;
}

// LOT mode clamps to broker min/max; nonpositive LOT falls back to broker minimum.
double SizingActionLots(const int mode, const string rawText, const double equity,
                        const double slPoints, const double valuePerPointPerLot,
                        const double volumeStep, const double minLot, const double maxLot,
                        bool &parsed)
{
   parsed = SizingIsNumericText(rawText);
   if(!parsed)
      return 0.0;
   double value = StringToDouble(rawText);
   if(mode == ABF_SIZE_LOT)
      return ClampLot(value, volumeStep, minLot, maxLot);
   if(mode == ABF_SIZE_PCT)
      return SizingLotsPercentRisk(value, equity, slPoints, valuePerPointPerLot, volumeStep);
   return SizingLotsRiskUsd(value, slPoints, valuePerPointPerLot, volumeStep);
}

// Observed LOT stepper: +/-0.01 with a 0.01 lower floor.
string SizingStepLotText(const string rawText, const int direction)
{
   double current = SizingIsNumericText(rawText) ? StringToDouble(rawText) : 0.0;
   double next = current + direction * 0.01;
   if(next < 0.01)
      next = 0.01;
   return DoubleToString(next, 2);
}

// Risk steppers have no captured step evidence; keep value unchanged (shortcut: upgrade with direct evidence).
string SizingStepOtherText(const string rawText, const int mode, const int direction)
{
   if(mode == ABF_SIZE_LOT)
      return SizingStepLotText(rawText, direction);
   return rawText;
}

// Editing while a setup is armed changes the box only; it must not redraw existing lines.
bool SizingShouldRedrawArmedLines(const bool setupArmed)
{
   return !setupArmed;
}

double SizingDisplayedRiskUsd(const double lots, const double slPoints, const double valuePerPointPerLot)
{
   return lots * slPoints * valuePerPointPerLot;
}

string SizingFormatSignedUsd(const double value)
{
   string sign = value >= 0.0 ? "+" : "-";
   return StringFormat("%s$%.2f", sign, MathAbs(value));
}

#endif // ABF_SIZING_MQH
