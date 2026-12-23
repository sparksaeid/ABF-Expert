// ABF Expert - 87 clone inputs in SRS Appendix A declaration order (FR-ENV-002).
// Archived SRS/reference fixture keeps 88 inputs; the sound session input is removed in clone per owner Q-014.
// Names, defaults and order MUST match presets/CAP-20261210-asfound.set.
// Types are MQL5 implementation types inferred from the preset literal forms.
#ifndef ABF_INPUTS_MQH
#define ABF_INPUTS_MQH

// Identity/limits
input long InpMagic = 990012;
input bool InpShowLiveRR = true;
input double InpDailyProfitLimit = 3.0;

// EMA
input int InpEMA1 = 20;
input int InpEMA2 = 60;
input int InpEMA3 = 100;
input int InpEMA4 = 200;
input int InpEMA5 = 400;
input int InpEMABars = 300;
input bool InpEMALabels = true;
input int InpTFStyle = 1;

// Screenshot/candles
input string InpShotFolder = "ABF_Journal";
input int InpShotDelayMs = 1200;
input int InpTFCandleCount = 30;
input int InpTFCandleOpacity = 50;
input int InpTFCandleGapPct = 4;

// Fibonacci
input int InpFibSwing = 8;
input double InpFibGoldenFrom = 0.618;
input double InpFibGoldenTo = 0.786;
input int InpFibExtendBars = 25;

// Lines
input int InpLineSoftPct = 35;
input bool InpSLTPDotted = true;
input color InpLineColEntry = 4294967295;
input color InpLineColSL = 4294967295;
input color InpLineColTP = 4294967295;
input int InpLineWidth = 1;
input int InpRRBasis = 1;

// Costs
input double InpCommissionPerLot = 0.0;
input double InpExtraCostPoints = 0.0;

// Hotkeys
input int InpHotkeyMod = 3;
input string InpHotkeys = "B,S,M,D,E,1,2,3,4,R,T,P,A,Q,C,W,L";
input bool InpKeysDefaultOn = false;
input bool InpIconButtons = true;
input int InpTradeOkSec = 30;

// Panel/misc
input double InpAutoPartialPct = 50.0;
input int InpFontScalePct = 0;
input int InpLineFontSize = 9;
input bool InpShowTradeSLTP = true;

// Sessions
input int InpSessionStyle = 0;
input bool InpTLShowTouches = true;
input bool InpSessionCountdown = true;
input int InpSessionCountdownMin = 5;
input bool InpSessionLocalDST = true;
input int InpTokyoOpen = 9;
input int InpTokyoClose = 18;
input int InpLondonOpen = 8;
input int InpLondonClose = 17;
input int InpNYOpen = 8;
input int InpNYClose = 17;

// Scalp drag
input double InpQuickDefaultR = 2.0;
input int InpQuickSnapPx = 8;
input int InpQuickMinPx = 6;

// Free scroll
input double InpFreeScrollMax = 6000.0;
input double InpFreeScrollMin = 1.0;
input bool InpAutoScrollOffInPast = true;

// Ichimoku
input int InpIchiTenkan = 9;
input int InpIchiKijun = 26;
input int InpIchiSenkouB = 52;
input bool InpIchiShowTenkan = true;
input bool InpIchiShowKijun = true;
input bool InpIchiShowCloud = true;
input bool InpIchiShowSpans = false;
input bool InpIchiShowChikou = false;
input int InpIchiBars = 150;
input int InpIchiCloudOpacity = 28;
input color InpIchiColTenkan = 5264367;
input color InpIchiColKijun = 16736809;
input color InpIchiColChikou = 4694083;
input color InpIchiColBull = 6318103;
input color InpIchiColBear = 856200;

// POC
input int InpPOCBars = 100;
input int InpPOCBins = 120;

// Defaults/risk
input double InpDefaultLot = 0.01;
input double InpDefaultRiskPct = 0.5;
input double InpDefaultRiskUSD = 10.0;
input int InpDefaultSL = 500;
input int InpDefaultTP = 500;
input int InpPendingOffset = 0;
input double InpRiskWarnPct = 2.0;
input bool InpLockSLAfterEntry = false;
input bool InpShowRSIWindow = false;
input double InpInitialBalance = 0.0;
input double InpDailyDDLimit = 5.0;
input double InpMaxDDLimit = 12.0;
input double InpAutoCloseDailyPct = 4.8;
input bool InpNewsIncludeMedium = false;
input double InpMaxLossPct = 3.0;

#endif // ABF_INPUTS_MQH
