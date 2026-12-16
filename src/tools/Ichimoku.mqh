// ABF Expert - Ichimoku object counts, families and options contract (FR-052; R-24).
#ifndef ABF_ICHIMOKU_MQH
#define ABF_ICHIMOKU_MQH

#include "IchimokuMath.mqh"
#include "../core/Inputs.mqh"

int IchimokuBaseCount(const int bars)
{
   return bars * 2 + (bars + InpIchiKijun) * 2; // T+K segments + CA+CB cloud displaced by Kijun
}

int IchimokuSpanCount(const int bars)
{
   return MathMax(0, bars + InpIchiKijun); // 176 default / 76 at Bars50
}

int IchimokuChikouCount(const int bars)
{
   return MathMax(0, bars - InpIchiKijun); // 124 default / 24 at Bars50
}

int IchimokuObjectCount(const int bars, const bool showSpans, const bool showChikou, const bool showTenkan,
                        const bool showKijun, const bool showCloud)
{
   int count = 0;
   if(showTenkan)
      count += bars;
   if(showKijun)
      count += bars;
   if(showCloud)
      count += (bars + InpIchiKijun) * 2;
   if(showSpans)
      count += IchimokuSpanCount(bars);
   if(showChikou)
      count += IchimokuChikouCount(bars);
   return count;
}

string IchimokuTenkanName(const int i) { return "ABFICH_T_" + IntegerToString(i); }
string IchimokuKijunName(const int i) { return "ABFICH_K_" + IntegerToString(i); }
string IchimokuCloudAName(const int i) { return "ABFICH_CA_" + IntegerToString(i); }
string IchimokuCloudBName(const int i) { return "ABFICH_CB_" + IntegerToString(i); }
string IchimokuChikouName(const int i) { return "ABFICH_H_" + IntegerToString(i); }

bool IchimokuShowTenkan() { return InpIchiShowTenkan; }
bool IchimokuShowKijun() { return InpIchiShowKijun; }
bool IchimokuShowCloud() { return InpIchiShowCloud; }
bool IchimokuShowSpans() { return InpIchiShowSpans; }
bool IchimokuShowChikou() { return InpIchiShowChikou; }
int IchimokuTenkanPeriod() { return InpIchiTenkan; }
int IchimokuKijunPeriod() { return InpIchiKijun; }
int IchimokuSenkouBPeriod() { return InpIchiSenkouB; }
int IchimokuOpacityPct() { return InpIchiCloudOpacity; }
int IchimokuBarsInput() { return InpIchiBars; }

// C102 malformed fixture CB rows with seconds are excluded from R-24 fits (recorded note).
bool IchimokuExcludeMalformedFixtureRows()
{
   return true;
}

#endif // ABF_ICHIMOKU_MQH
