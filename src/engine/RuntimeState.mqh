// ABF Expert - runtime state and symbol helpers.
#ifndef ABF_RUNTIME_STATE_MQH
#define ABF_RUNTIME_STATE_MQH

PanelObject g_rtPanelBase[];
PanelState g_rtPanelState;
EntrySetup g_rtSetup;
RrControlsState g_rtRrState;
int g_rtSizeMode = ABF_SIZE_LOT;
bool g_rtMarketBuy = false;
bool g_rtProfitLimitOn = false;
bool g_rtRiskGuardOn = false;
bool g_rtAutoCloseDdOn = false;
bool g_rtTrailOn = false;
bool g_rtPtrailOn = false;
bool g_rtAutoCloseOn = false;
bool g_rtObjectsVisible = true;
bool g_rtKeysOn = false;
bool g_rtDarkTheme = false;
bool g_rtSoundOn = true;
bool g_rtFreeScrollOn = false;
bool g_rtShotOn = false;
bool g_rtScalpOn = false;
bool g_rtBosOn = false;
bool g_rtChochOn = false;
bool g_rtPriceLockOn = false;
int g_rtQuickRrActive = 0;
datetime g_rtLastBarTime = 0;
datetime g_rtNewsLastFetch = 0;
bool g_rtNewsRetryPending = false;
bool g_rtTlSlot[5];
bool g_rtEmaSlot[5];
bool g_rtFibSlot[5];
bool g_rtPocSlot[5];
bool g_rtTfcSlot[4];
bool g_rtTfLineOn[5];
bool g_rtEmaChip[5];
int g_rtDragMode = 0;
int g_rtDragLastX = 0;
int g_rtDragLastY = 0;
int g_rtDdOffsetX = 0;
int g_rtDdOffsetY = 0;
double g_rtLastDailyDd = 0.0;
double g_rtLastTotalDd = 0.0;
bool g_rtTrailResetPending = false;
bool g_rtScalpDragging = false;
int g_rtScalpStartX = 0;
int g_rtScalpStartY = 0;
double g_rtScalpEntryPrice = 0.0;
int g_rtMouseX = 0;
int g_rtMouseY = 0;
bool g_rtMouseKnown = false;
bool g_rtMouseLeftDown = false;

long RtAccount() { return AccountInfoInteger(ACCOUNT_LOGIN); }
string RtKey(const string suffix) { return StatePanelKey(_Symbol, RtAccount(), suffix); }
double RtPoint() { return SymbolInfoDouble(_Symbol, SYMBOL_POINT); }
double RtVolumeStep() { return SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP); }
double RtMinLot() { return SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN); }
double RtMaxLot() { return SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX); }

double RtLivePrice(const bool isBuy)
{
   return isBuy ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
}

double RtBoxPoints(const string objectName, const double fallback)
{
   double value = StringToDouble(ObjectGetString(ChartID(), objectName, OBJPROP_TEXT));
   return value <= 0.0 ? fallback : value;
}


#endif // ABF_RUNTIME_STATE_MQH
