// ABF Expert - setup line colors/styles/fonts and bounded soft-color curve (FR-012/013/018, R-31).
#ifndef ABF_SETUP_STYLE_MQH
#define ABF_SETUP_STYLE_MQH

#include "../core/Inputs.mqh"
#include "../themes/Themes.mqh"

long SetupMixColor(const long c0, const long c1, const double t)
{
   double u = MathMax(0.0, MathMin(1.0, t));
   int r = (int)MathRound((c0 & 0xFF) * (1.0 - u) + (c1 & 0xFF) * u);
   int g = (int)MathRound(((c0 >> 8) & 0xFF) * (1.0 - u) + ((c1 >> 8) & 0xFF) * u);
   int b = (int)MathRound(((c0 >> 16) & 0xFF) * (1.0 - u) + ((c1 >> 16) & 0xFF) * u);
   return (long)r | ((long)g << 8) | ((long)b << 16);
}

long SetupLightAutoSample(const int role, const int idx)
{
   long entryCols[17] = {2234131, 2365717, 2694682, 2958111, 3089697, 3418662, 3681835,
                         3813677, 4142386, 4405814, 4537401, 4866365, 5129538, 5261381,
                         5590089, 5853518, 5985104};
   long slCols[17] = {4536050, 4667634, 4930802, 5128435, 5260019, 5523187, 5786355,
                      5852403, 6115572, 6378740, 6510324, 6707956, 6971125, 7102709,
                      7365877, 7629045, 7695093};
   long tpCols[17] = {8493320, 8559114, 8756239, 8887828, 9019159, 9150748, 9347873,
                      9413667, 9545256, 9742381, 9808176, 10005300, 10136889, 10202684,
                      10399809, 10597190, 10662984};
   if(role == 0)
      return entryCols[idx];
   if(role == 1)
      return slCols[idx];
   return tpCols[idx];
}

// R-31 bounded lookup: exact sampled light-theme colors at 0..80 (5-point steps), saturation >=80.
// Exact continuous interpolation law is unsampled; piecewise linear between observed samples is bounded.
long SetupAutoColor(const int role, const int softPct, const bool dark)
{
   if(dark)
   {
      // shortcut: dark-theme soft blend reuses the observed light saturation slope; upgrade when dark variation is captured.
      long base = ThemeChartColor(role == 0 ? "foreground" : (role == 1 ? "down" : "up"), true);
      long bg = ThemeChartColor("background", true);
      double alpha = (double)MathMax(0, MathMin(80, softPct)) / 80.0 * 0.258;
      return SetupMixColor(base, bg, alpha);
   }
   int pct = MathMax(0, MathMin(80, softPct));
   int idx = pct / 5;
   int rem = pct % 5;
   long c0 = SetupLightAutoSample(role, idx);
   if(rem == 0)
      return c0;
   long c1 = SetupLightAutoSample(role, idx + 1);
   return SetupMixColor(c0, c1, (double)rem / 5.0);
}

long SetupLineColor(const int role, const long explicitColor, const int softPct, const bool dark)
{
   if((ulong)explicitColor != 4294967295)
      return explicitColor;
   return SetupAutoColor(role, softPct, dark);
}

int SetupLineStyle(const int role, const bool slTpDotted)
{
   if(role == 0)
      return 0;
   return slTpDotted ? 2 : 0;
}

int SetupLineWidthValue(const int width)
{
   return width > 0 ? width : 1;
}

int SetupTextFontSize(const int fontSize)
{
   return fontSize > 0 ? fontSize : 9;
}

int SetupGridFontSize(const int fontSize)
{
   int base = SetupTextFontSize(fontSize);
   return base > 2 ? base - 2 : 1;
}

#endif // ABF_SETUP_STYLE_MQH
