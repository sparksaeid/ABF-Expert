// ABF Expert - runtime renderers: RSI 3-push divergence and supply/demand zones subset.
// Uses contract math/names; bounded recency/selection residuals remain declared (FR-047/048).
#ifndef ABF_TOOL_ENGINE_RSI_SD_MQH
#define ABF_TOOL_ENGINE_RSI_SD_MQH

#include "../tools/RsiDivergence.mqh"
#include "../tools/SupplyDemand.mqh"
void RtDrawRsiPattern(const long chartId, ToolBar &bars[], const int i0, const int i1, const int i2,
                      const double p0, const double p1, const double p2, const double r0,
                      const double r1, const double r2, const bool bull)
{
   long lineCol = RsiDivColor(bull);
   long epoch = (long)bars[i2].time;
   string l1 = RsiDivLineName(bull, epoch, 1);
   RtDrawTrendLine(chartId, l1, bars[i0].time, p0, bars[i1].time, p1, lineCol);
   ObjectSetInteger(chartId, l1, OBJPROP_WIDTH, 2);
   string l2 = RsiDivLineName(bull, epoch, 2);
   RtDrawTrendLine(chartId, l2, bars[i1].time, p1, bars[i2].time, p2, lineCol);
   ObjectSetInteger(chartId, l2, OBJPROP_WIDTH, 2);
   string lbl = RsiDivLabelName(bull, epoch);
   double labelPrice = RtRsiLabelPrice(chartId, bars[i2].time, p2, bull);
   RtDrawTextObj(chartId, lbl, bars[i2].time, labelPrice, RsiDivLabelText(bull), lineCol);
   ObjectSetString(chartId, lbl, OBJPROP_FONT, "Arial");
   ObjectSetInteger(chartId, lbl, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, lbl, OBJPROP_ANCHOR, 1);
   if(RsiShowWindowInput())
   {
      double rv[3];
      rv[0] = r0; rv[1] = r1; rv[2] = r2;
      double pv[3];
      pv[0] = p0; pv[1] = p1; pv[2] = p2;
      int idxs[3];
      idxs[0] = i0; idxs[1] = i1; idxs[2] = i2;
      for(int k = 0; k < 3; k++)
      {
         string rn = RsiWindowLabelName(bull, epoch, k);
         double y = pv[k];
         RtDrawTextObj(chartId, rn, bars[idxs[k]].time, y, DoubleToString(rv[k], 1), lineCol);
         ObjectSetString(chartId, rn, OBJPROP_FONT, "Arial");
         ObjectSetInteger(chartId, rn, OBJPROP_FONTSIZE, 8);
      }
      string rl1 = RsiWindowLineName(bull, epoch, 1);
      RtDrawTrendLine(chartId, rl1, bars[i0].time, p0, bars[i1].time, p1, lineCol);
      ObjectSetInteger(chartId, rl1, OBJPROP_WIDTH, 2);
      string rl2 = RsiWindowLineName(bull, epoch, 2);
      RtDrawTrendLine(chartId, rl2, bars[i1].time, p1, bars[i2].time, p2, lineCol);
      ObjectSetInteger(chartId, rl2, OBJPROP_WIDTH, 2);
   }
}
void RtToolDrawRsiDivergence(const long chartId)
{
   ToolBar bars[];
   if(!RtLoadBars(_Symbol, PERIOD_CURRENT, 700, bars))
      return;
   int n = ArraySize(bars);
   if(n < 80)
      return;
   int lastClosed = n - 2;
   double closes[];
   ArrayResize(closes, n);
   for(int i = 0; i < n; i++)
      closes[i] = bars[i].close;
   int phIdx[200];
   double phPrice[200];
   double phRsi[200];
   int nPh = 0;
   int plIdx[200];
   double plPrice[200];
   double plRsi[200];
   int nPl = 0;
   for(int i = 5; i <= lastClosed - 5; i++)
   {
      if(i < 14)
         continue;
      double rsiVal = RsiWilder14(closes, i);
      if(nPh < 200 && RsiStrictPivotHigh(bars, i, 5))
      {
         phIdx[nPh] = i;
         phPrice[nPh] = bars[i].high;
         phRsi[nPh] = rsiVal;
         nPh++;
      }
      if(nPl < 200 && RsiStrictPivotLow(bars, i, 5))
      {
         plIdx[nPl] = i;
         plPrice[nPl] = bars[i].low;
         plRsi[nPl] = rsiVal;
         nPl++;
      }
   }
   for(int side = 0; side < 2; side++)
   {
      bool bull = side == 1;
      int count = bull ? nPl : nPh;
      if(count < 3)
         continue;
      for(int k = count - 1; k >= 2; k--)
      {
         double p3[3];
         int r3[3];
         int i0, i1, i2;
         double r0, r1, r2;
         if(bull)
         {
            p3[0] = plPrice[k - 2]; p3[1] = plPrice[k - 1]; p3[2] = plPrice[k];
            r3[0] = (int)MathRound(plRsi[k - 2]); r3[1] = (int)MathRound(plRsi[k - 1]);
            r3[2] = (int)MathRound(plRsi[k]);
            i0 = plIdx[k - 2]; i1 = plIdx[k - 1]; i2 = plIdx[k];
            r0 = plRsi[k - 2]; r1 = plRsi[k - 1]; r2 = plRsi[k];
            if(!RsiBullTriplet(p3, r3))
               continue;
         }
         else
         {
            p3[0] = phPrice[k - 2]; p3[1] = phPrice[k - 1]; p3[2] = phPrice[k];
            r3[0] = (int)MathRound(phRsi[k - 2]); r3[1] = (int)MathRound(phRsi[k - 1]);
            r3[2] = (int)MathRound(phRsi[k]);
            i0 = phIdx[k - 2]; i1 = phIdx[k - 1]; i2 = phIdx[k];
            r0 = phRsi[k - 2]; r1 = phRsi[k - 1]; r2 = phRsi[k];
            if(!RsiBearTriplet(p3, r3))
               continue;
         }
         if(lastClosed - i2 > RsiRecencyBars() || lastClosed - i2 < RsiMinAgeBars()) continue;
         RtDrawRsiPattern(chartId, bars, i0, i1, i2, p3[0], p3[1], p3[2], r0, r1, r2, bull);
      }
   }
}
double RtSdAtr14(ToolBar &bars[], const int endIndex)
{
   if(endIndex < 1)
      return 0.0;
   int start = endIndex - 13;
   if(start < 1)
      start = 1;
   double sum = 0.0;
   int cnt = 0;
   for(int i = start; i <= endIndex; i++)
   {
      double prevClose = bars[i - 1].close;
      double tr = MathMax(bars[i].high - bars[i].low,
                          MathMax(MathAbs(bars[i].high - prevClose), MathAbs(bars[i].low - prevClose)));
      sum += tr;
      cnt++;
   }
   return cnt > 0 ? sum / cnt : 0.0;
}
void RtSdAverages(ToolBar &bars[], const int endIndex, double &avgBody, double &avgVol)
{
   int start = endIndex - 19;
   if(start < 0)
      start = 0;
   double bodySum = 0.0;
   double volSum = 0.0;
   int cnt = 0;
   for(int i = start; i <= endIndex; i++)
   {
      bodySum += MathAbs(bars[i].close - bars[i].open);
      volSum += (double)bars[i].tick_volume;
      cnt++;
   }
   avgBody = cnt > 0 ? bodySum / cnt : 0.0;
   avgVol = cnt > 0 ? volSum / cnt : 0.0;
}

void RtToolDrawSupplyDemand(const long chartId)
{
   ENUM_TIMEFRAMES tfs[8];
   tfs[0] = PERIOD_M1; tfs[1] = PERIOD_M5; tfs[2] = PERIOD_M15; tfs[3] = PERIOD_M30;
   tfs[4] = PERIOD_H1; tfs[5] = PERIOD_H4; tfs[6] = PERIOD_D1; tfs[7] = PERIOD_W1;
   int chartPeriodSec = PeriodSeconds(PERIOD_CURRENT); datetime t2 = iTime(_Symbol, PERIOD_CURRENT, 0) + 40 * chartPeriodSec;
   int id = 0;
   for(int slot = 0; slot < SdSlotCount(); slot++)
   {
      if(PeriodSeconds(tfs[slot]) < chartPeriodSec) continue;
      ToolBar bars[];
      if(!RtLoadBars(_Symbol, tfs[slot], 3000, bars))
         continue;
      int n = ArraySize(bars);
      if(n < 60)
         continue;
      int lastClosed = n - 2;
      int drawn = 0;
      int start = MathMax(0, lastClosed - SdLookbackBars());
      for(int i = start; i <= lastClosed - 2 && drawn < 100; i++)
      {
         if(tfs[slot] == PERIOD_M1 && lastClosed - i < SdMinAgeBars()) continue;
         bool demand = bars[i].close > bars[i].open && bars[i + 1].close < bars[i + 1].open &&
                       bars[i + 2].close > bars[i + 2].open && bars[i + 2].close > bars[i].close;
         bool supply = bars[i].close < bars[i].open && bars[i + 1].close > bars[i + 1].open &&
                       bars[i + 2].close < bars[i + 2].open && bars[i + 2].close < bars[i].close;
         if(!demand && !supply)
            continue;
         double range = bars[i].high - bars[i].low;
         double body = MathAbs(bars[i].close - bars[i].open);
         double atr = RtSdAtr14(bars, i);
         double avgBody = 0.0, avgVol = 0.0;
         RtSdAverages(bars, i, avgBody, avgVol);
         if(!SdStrongMother(body, range, atr, avgBody, (double)bars[i].tick_volume, avgVol))
            continue;
         if(!SdOppositeRangeOk(bars[i + 1].high - bars[i + 1].low, range))
            continue;
         double confBody = MathAbs(bars[i + 2].close - bars[i + 2].open);
         if(!SdConfirmationStrong(confBody, atr))
            continue;
         double top = bars[i].high;
         double bottom = bars[i].low;
         if(top <= bottom)
            continue;
         string grade = "";
         if(SdGradeA(bars[i + 1].high, bars[i + 1].low, top, bottom))
            grade = "A";
         else if(SdGradeB(bars[i + 1].open, bars[i + 1].close, bars[i + 1].high,
                          bars[i + 1].low, top, bottom, atr))
            grade = "B";
         else
            continue;
         bool broken = false;
         int touches = 0;
         bool inTouch = false;
         for(int j = i + 3; j <= lastClosed; j++)
         {
            if((demand && bars[j].close < bottom) || (supply && bars[j].close > top))
            {
               broken = true;
               break;
            }
            bool touch = bars[j].high >= bottom && bars[j].low <= top;
            if(touch && !inTouch)
               touches++;
            inTouch = touch;
         }
         if(broken)
            continue;
         long oCol, rCol, tCol;
         int zoneStyle = grade == "A" ? 0 : 2;
         bool fresh = touches == 0;
         if(!g_rtDarkTheme)
         {
            if(demand)
            {
               oCol = fresh ? 11450449 : 13094536;
               rCol = fresh ? (grade == "B" ? 15790814 : 14935746)
                            : (grade == "B" ? 16185323 : 15593432);
               tCol = fresh ? 10792764 : 12765821;
            }
            else
            {
               oCol = fresh ? 7566834 : 10461430;
               rCol = fresh ? (grade == "B" ? 15066621 : 13553659)
                            : (grade == "B" ? 15724798 : 14737660);
               tCol = fresh ? 6448369 : 9869557;
            }
         }
         else
         {
            if(demand)
            {
               oCol = fresh ? 8554786 : 6579741;
               rCol = fresh ? (grade == "B" ? 3419158 : 4472600)
                            : (grade == "B" ? 2958357 : 3682582);
               tCol = fresh ? 9345060 : 6974750;
            }
            else
            {
               oCol = fresh ? 4671427 : 3881100;
               rCol = fresh ? (grade == "B" ? 2695220 : 3090513)
                            : (grade == "B" ? 2497575 : 2761275);
               tCol = fresh ? 4935129 : 4078487;
            }
         }
         datetime t1 = bars[i].time;
         string slotTf = SdSlotTf(slot);
         string tip = SdTooltip(slotTf, demand, grade, touches);
         string rectName = SdRectName(id);
         RtDrawRectObj(chartId, rectName, t1, top, t2, bottom, rCol, true);
         ObjectSetInteger(chartId, rectName, OBJPROP_STYLE, 0);
         ObjectSetInteger(chartId, rectName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, rectName, OBJPROP_TOOLTIP, tip);
         string zoneName = SdZoneName(id);
         RtDrawRectObj(chartId, zoneName, t1, top, t2, bottom, oCol, false);
         ObjectSetInteger(chartId, zoneName, OBJPROP_STYLE, zoneStyle);
         ObjectSetInteger(chartId, zoneName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, zoneName, OBJPROP_TOOLTIP, tip);
         string labelName = SdLabelName(id);
         string labelText = fresh
            ? slotTf + (demand ? "  DEMAND  " : "  SUPPLY  ") + grade
            : SdLabelPattern(slotTf, demand, grade, touches);
         RtDrawTextObj(chartId, labelName, t2, top, labelText, tCol);
         ObjectSetString(chartId, labelName, OBJPROP_FONT, "Segoe UI Semibold");
         ObjectSetInteger(chartId, labelName, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(chartId, labelName, OBJPROP_ANCHOR, 6);
         ObjectSetInteger(chartId, labelName, OBJPROP_WIDTH, 1);
         ObjectSetString(chartId, labelName, OBJPROP_TOOLTIP, tip);
         id++;
         drawn++;
      }
   }
}

#endif // ABF_TOOL_ENGINE_RSI_SD_MQH
