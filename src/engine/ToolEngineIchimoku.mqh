// ABF Expert - runtime overlay renderers: Ichimoku and session bands subset.
// Contract formulas/names preserved; full MT5 parity/opacity visual checks remain release gates (FR-051/052).
#ifndef ABF_TOOL_ENGINE_ICHIMOKU_MQH
#define ABF_TOOL_ENGINE_ICHIMOKU_MQH

#include "../tools/Ichimoku.mqh"
#include "../tools/Sessions.mqh"

void RtToolDrawSessions(const long chartId)
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime today = StructToTime(dt);
   // Live evidence: reference band sentinels center on live Bid with half-span 1000*(Bid+1),
   // i.e. top=1001*Bid+1000 and bottom=-(999*Bid+1000); residual delta is snapshot price.
   double base = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(base <= 0.0)
      base = ChartGetDouble(chartId, CHART_PRICE_MAX, 0);
   double halfSpan = 1000.0 * (base + 1.0);
   double pmax = base + halfSpan;
   double pmin = base - halfSpan;
   if(pmax <= pmin)
      return;
   int openInputs[3];
   int closeInputs[3];
   openInputs[0] = InpTokyoOpen; openInputs[1] = InpLondonOpen; openInputs[2] = InpNYOpen;
   closeInputs[0] = InpTokyoClose; closeInputs[1] = InpLondonClose; closeInputs[2] = InpNYClose;
   for(int offset = SessionDayOffsetMin(); offset <= SessionDayOffsetMax(); offset++)
   {
      datetime dayStart = today - offset * 86400;
      for(int s = 0; s < SessionCount(); s++)
      {
         int openMin = SessionServerOpenMinutes(s, openInputs[s]);
         int closeMin = SessionServerCloseMinutes(s, closeInputs[s], InpSessionLocalDST);
         if(closeMin <= openMin)
            closeMin += 1440;
         datetime t1 = dayStart + openMin * 60;
         datetime t2 = dayStart + closeMin * 60;
         string name = SessionBandName(offset, s);
         RtDrawRectObj(chartId, name, t1, pmax, t2, pmin, SessionBandColor(s), true);
         ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
         ObjectSetInteger(chartId, name, OBJPROP_STYLE, InpSessionStyle);
      }
   }
}

datetime RtIchimokuShiftedTime(ToolBar &bars[], const int index, const int kijun, const int periodSec)
{
   int n = ArraySize(bars);
   int target = index + kijun;
   if(target < n)
      return bars[target].time;
   return bars[n - 1].time + (datetime)((target - (n - 1)) * periodSec);
}

void RtDrawCloudTriangle(const long chartId, const string name, const datetime t1,
                         const double p1, const datetime t2, const double p2,
                         const datetime t3, const double p3, const long lineColor)
{
   if(ObjectFind(chartId, name) < 0)
      ObjectCreate(chartId, name, OBJ_TRIANGLE, 0, t1, p1, t2, p2, t3, p3);
   ObjectMove(chartId, name, 0, t1, p1);
   ObjectMove(chartId, name, 1, t2, p2);
   ObjectMove(chartId, name, 2, t3, p3);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_FILL, true);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
   ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
}

void RtToolDrawIchimoku(const long chartId)
{
   int barsOut = IchimokuBarsInput();
   int kijun = IchimokuKijunPeriod();
   int tenkanP = IchimokuTenkanPeriod();
   int senkouP = IchimokuSenkouBPeriod();
   if(barsOut <= 0 || kijun <= 0 || tenkanP <= 0 || senkouP <= 0)
      return;
   int maxP = (int)MathMax((double)tenkanP, MathMax((double)kijun, (double)senkouP));
   int need = barsOut + kijun + maxP + kijun + 20;
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, need, bars))
      return;
   int n = ArraySize(bars);
   if(n < barsOut + kijun + maxP + 2)
      return;
   int periodSec = PeriodSeconds(PERIOD_CURRENT);
   int start = n - 1 - barsOut;
   for(int seg = 0; seg < barsOut; seg++)
   {
      int a = start + seg;
      int b = a + 1;
      if(b >= n)
         break;
      if(IchimokuShowTenkan())
      {
         double pa = IchimokuMidPrice(bars, a, tenkanP);
         double pb = IchimokuMidPrice(bars, b, tenkanP);
         string name = IchimokuTenkanName((int)bars[b].time);
         RtDrawTrendLine(chartId, name, bars[a].time, pa, bars[b].time, pb, InpIchiColTenkan);
         ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
      }
      if(IchimokuShowKijun())
      {
         double pa = IchimokuMidPrice(bars, a, kijun);
         double pb = IchimokuMidPrice(bars, b, kijun);
         string name = IchimokuKijunName((int)bars[b].time);
         RtDrawTrendLine(chartId, name, bars[a].time, pa, bars[b].time, pb, InpIchiColKijun);
         ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 2);
         ObjectSetString(chartId, name, OBJPROP_TOOLTIP, "\n");
      }
   }
   int spanSegs = barsOut + kijun;
   int start2 = n - 1 - spanSegs;
   long bgColor = ChartGetInteger(chartId, CHART_COLOR_BACKGROUND);
   int opacity = IchimokuOpacityPct();
   for(int seg = 0; seg < spanSegs && start2 >= 0; seg++)
   {
      int a = start2 + seg;
      int b = a + 1;
      if(b >= n || a < maxP)
         break;
      datetime ta = RtIchimokuShiftedTime(bars, a, kijun, periodSec);
      datetime tb = RtIchimokuShiftedTime(bars, b, kijun, periodSec);
      int segSec = (int)(tb - ta);
      if(segSec <= 0)
         segSec = periodSec;
      double aTen = IchimokuMidPrice(bars, a, tenkanP);
      double aKij = IchimokuMidPrice(bars, a, kijun);
      double aSpanA = IchimokuSpanA(aTen, aKij);
      double aSpanB = IchimokuMidPrice(bars, a, senkouP);
      double bTen = IchimokuMidPrice(bars, b, tenkanP);
      double bKij = IchimokuMidPrice(bars, b, kijun);
      double bSpanA = IchimokuSpanA(bTen, bKij);
      double bSpanB = IchimokuMidPrice(bars, b, senkouP);
      if(IchimokuShowCloud())
      {
         // Live R6/R7/R10/nonR/004/001/003 evidence: tie-break equal spans by the other
         // cloud endpoint, defaulting to bull on a fully flat segment.
         bool bullA = aSpanA > aSpanB ||
                      (aSpanA == aSpanB && bSpanA >= bSpanB);
         long colA = IchimokuBlendColor(opacity, bullA ? InpIchiColBull : InpIchiColBear, bgColor);
         string nameA = IchimokuCloudAName((int)tb);
         RtDrawCloudTriangle(chartId, nameA, ta, aSpanA, ta, aSpanB, tb, bSpanA, colA);
         bool bullB = bSpanA > bSpanB ||
                      (bSpanA == bSpanB && aSpanA >= aSpanB);
         long colB = IchimokuBlendColor(opacity, bullB ? InpIchiColBull : InpIchiColBear, bgColor);
         string nameB = IchimokuCloudBName((int)tb);
         double diffA = aSpanA - aSpanB;
         double diffB = bSpanA - bSpanB;
         if(diffA * diffB < 0.0)
         {
            // Live evidence: CB splits at the intra-segment A/B intersection, rounding
            // the crossing offset to the nearest second and keeping (tb,bA),(tb,bB) order.
            double frac = diffA / (diffA - diffB);
            datetime tCross = ta + (int)MathRound(frac * (double)segSec);
            double pCross = aSpanA + (bSpanA - aSpanA) * frac;
            RtDrawCloudTriangle(chartId, nameB, tCross, pCross, tb, bSpanA, tb, bSpanB, colB);
         }
         else
            RtDrawCloudTriangle(chartId, nameB, ta, aSpanA, tb, bSpanB, tb, bSpanA, colB);
      }
      if(IchimokuShowSpans())
      {
         string spanA = "ABFICH_A_" + IntegerToString(seg);
         RtDrawTrendLine(chartId, spanA, ta, aSpanA, tb, bSpanA, InpIchiColBull);
         string spanB = "ABFICH_B_" + IntegerToString(seg);
         RtDrawTrendLine(chartId, spanB, ta, aSpanB, tb, bSpanB, InpIchiColBear);
      }
   }
   if(IchimokuShowChikou())
   {
      int chSegs = (int)IchimokuChikouCount(barsOut);
      int start3 = n - 1 - chSegs;
      for(int seg = 0; seg < chSegs; seg++)
      {
         int a = start3 + seg;
         int b = a + 1;
         if(a < 0 || b >= n)
            break;
         datetime ta = bars[a].time - kijun * periodSec;
         datetime tb = bars[b].time - kijun * periodSec;
         string name = IchimokuChikouName((int)bars[b].time);
         RtDrawTrendLine(chartId, name, ta, bars[a].close, tb, bars[b].close, InpIchiColChikou);
         ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 1);
      }
   }
}

#endif // ABF_TOOL_ENGINE_ICHIMOKU_MQH
