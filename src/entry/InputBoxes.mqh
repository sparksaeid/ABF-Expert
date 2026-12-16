// ABF Expert - SL/TP/RR input boxes, steppers and action fallbacks (FR-008, FR-009).
#ifndef ABF_INPUT_BOXES_MQH
#define ABF_INPUT_BOXES_MQH

#include "../core/Inputs.mqh"
#include "Sizing.mqh"

double InputActionPoints(const string rawText, const double inputDefault)
{
   if(!SizingIsNumericText(rawText))
      return inputDefault;
   double value = StringToDouble(rawText);
   if(value <= 0.0)
      return inputDefault;
   return value;
}

double InputStepPoints(const double current, const int direction)
{
   return MathMax(1.0, current + direction * 10.0);
}

string InputStepPointsText(const string rawText, const int direction)
{
   double current = SizingIsNumericText(rawText) ? StringToDouble(rawText) : InpDefaultSL;
   return DoubleToString(InputStepPoints(current, direction), 0);
}

double InputSlActionPoints(const string rawText)
{
   return InputActionPoints(rawText, InpDefaultSL);
}

double InputTpActionPoints(const string rawText)
{
   return InputActionPoints(rawText, InpDefaultTP);
}

// RR box: independent from line geometry; +/-0.5 stepper; QR=0 falls back to InpQuickDefaultR on scalp TP.
double InputRrStep(const double current, const int direction)
{
   return current + direction * 0.5;
}

string InputRrStepText(const string rawText, const int direction)
{
   double current = SizingIsNumericText(rawText) ? StringToDouble(rawText) : InpQuickDefaultR;
   return DoubleToString(InputRrStep(current, direction), 1);
}

double InputRrActionValue(const string rawText)
{
   if(!SizingIsNumericText(rawText))
      return InpQuickDefaultR;
   double value = StringToDouble(rawText);
   if(value == 0.0)
      return InpQuickDefaultR;
   return value;
}

#endif // ABF_INPUT_BOXES_MQH
