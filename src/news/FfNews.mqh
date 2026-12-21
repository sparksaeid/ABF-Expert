// ABF Expert - FF News single-allowlisted fetch/filter/log/cache contract (FR-054; R-34).
#ifndef ABF_FF_NEWS_MQH
#define ABF_FF_NEWS_MQH

#include "../core/Inputs.mqh"
#include "../core/State.mqh"

string FfNewsUrl()
{
   return "https://nfs.faireconomy.media/ff_calendar_thisweek.json";
}

string FfNewsTextName(const int i) { return "PP_NEWS_T_" + IntegerToString(i); }
string FfNewsLineName(const int i) { return "PP_NEWS_L_" + IntegerToString(i); }

bool FfNewsIncludeImpact(const string impact, const bool includeMedium)
{
   if(impact == "High")
      return true;
   if(impact == "Medium")
      return includeMedium;
   return false; // Low (96 events observed) always excluded
}

int FfNewsObjectCount(const int events, const int uniqueTimes)
{
   return events + uniqueTimes;
}

int FfNewsRetrySeconds()
{
   return 301; // observed ~301s cadence (min300.76/max302.33/mean301.47)
}

bool FfNewsRetryDue(const int elapsedSeconds)
{
   return elapsedSeconds >= FfNewsRetrySeconds();
}

int FfNewsCountImpact(const string json, const string impact)
{
   int count = 0;
   int start = 0;
   while(true)
   {
      int p = StringFind(json, "\"impact\"", start);
      if(p < 0)
         break;
      int colon = StringFind(json, ":", p);
      if(colon < 0)
         break;
      int q1 = StringFind(json, "\"", colon + 1);
      int q2 = q1 >= 0 ? StringFind(json, "\"", q1 + 1) : -1;
      if(q1 < 0 || q2 < 0)
         break;
      string value = StringSubstr(json, q1 + 1, q2 - q1 - 1);
      if(value == impact)
         count++;
      start = q2 + 1;
   }
   return count;
}

int FfNewsSelectedEvents(const string json, const bool includeMedium)
{
   int selected = FfNewsCountImpact(json, "High");
   if(includeMedium)
      selected += FfNewsCountImpact(json, "Medium");
   return selected;
}

bool FfNewsFailureEmitsAlert()
{
   return false; // 0 Alert lines observed on failure
}

string FfNewsFailureLog(const int errorCode)
{
   return "ABF Expert: news WebRequest failed (error " + IntegerToString(errorCode) +
          "). In MT5 go to Tools > Options > Expert Advisors, tick \"Allow WebRequest for listed URL\" and add: https://nfs.faireconomy.media";
}

string FfNewsFailureLog4014() { return FfNewsFailureLog(4014); }

string FfNewsLoadedFreshLog(const int events)
{
   return "ABF Expert: news loaded - " + IntegerToString(events) +
          " event(s) plotted from https://nfs.faireconomy.media/ff_calendar_thisweek.json";
}

string FfNewsLoadedCacheLog(const int events, const int ageMinutes)
{
   return "ABF Expert: news loaded - " + IntegerToString(events) +
          " event(s) plotted (shared cache, " + IntegerToString(ageMinutes) + " min old).";
}

bool FfNewsIncludeMediumInput() { return InpNewsIncludeMedium; }

string FfNewsGetField(const string json, const int fromPos, const string field)
{
   int key = StringFind(json, "\"" + field + "\"", fromPos);
   if(key < 0)
      return "";
   int colon = StringFind(json, ":", key);
   if(colon < 0)
      return "";
   int q1 = StringFind(json, "\"", colon + 1);
   int q2 = q1 >= 0 ? StringFind(json, "\"", q1 + 1) : -1;
   if(q1 < 0 || q2 < 0)
      return "";
   return StringSubstr(json, q1 + 1, q2 - q1 - 1);
}

datetime FfNewsParseDate(const string iso)
{
   if(StringLen(iso) < 19)
      return 0;
   string dateText = StringSubstr(iso, 0, 4) + "." + StringSubstr(iso, 5, 2) + "." +
                     StringSubstr(iso, 8, 2) + " " + StringSubstr(iso, 11, 2) + ":" +
                     StringSubstr(iso, 14, 2) + ":" + StringSubstr(iso, 17, 2);
   return StringToTime(dateText);
}

// Plot PP_NEWS_T_<i> per selected event and PP_NEWS_L_<i> per unique event time.
int FfNewsPlotSelected(const long chartId, const string json, const bool includeMedium,
                       int &eventsPlotted, int &uniqueLines)
{
   eventsPlotted = 0;
   uniqueLines = 0;
   datetime uniqueTimes[128];
   int search = 0;
   double textPrice = ChartGetDouble(chartId, CHART_PRICE_MAX, 0);
   while(true)
   {
      int titlePos = StringFind(json, "\"title\"", search);
      if(titlePos < 0)
         break;
      string impact = FfNewsGetField(json, titlePos, "impact");
      if(FfNewsIncludeImpact(impact, includeMedium))
      {
         string title = FfNewsGetField(json, titlePos, "title");
         string dateText = FfNewsGetField(json, titlePos, "date");
         datetime eventTime = FfNewsParseDate(dateText);
         string textName = FfNewsTextName(eventsPlotted);
         if(ObjectFind(chartId, textName) < 0)
            ObjectCreate(chartId, textName, OBJ_TEXT, 0, eventTime, textPrice);
         ObjectSetString(chartId, textName, OBJPROP_TEXT, title);
         ObjectSetInteger(chartId, textName, OBJPROP_COLOR, 15871);
         eventsPlotted++;
         bool seen = false;
         for(int k = 0; k < uniqueLines; k++)
            if(uniqueTimes[k] == eventTime)
               seen = true;
         if(!seen && uniqueLines < 128)
         {
            uniqueTimes[uniqueLines] = eventTime;
            string lineName = FfNewsLineName(uniqueLines);
            if(ObjectFind(chartId, lineName) < 0)
               ObjectCreate(chartId, lineName, OBJ_VLINE, 0, eventTime, 0);
            ObjectSetInteger(chartId, lineName, OBJPROP_COLOR, 15871);
            uniqueLines++;
         }
      }
      search = titlePos + 7;
   }
   return eventsPlotted + uniqueLines;
}

string FfNewsCacheFile()
{
   return "ABF_news_cache.bin";
}

bool FfNewsCacheFresh(const int ageMinutes)
{
   // Exact shared-cache expiry is unobserved (reuse observed through 11 min);
   // 12h bound is a declared shortcut until an expiry capture exists.
   return ageMinutes >= 0 && ageMinutes <= 720;
}

bool FfNewsLoadCache(string &body, int &ageMinutes)
{
   body = "";
   ageMinutes = -1;
   int handle = FileOpen(FfNewsCacheFile(), FILE_READ | FILE_BIN | FILE_COMMON);
   if(handle == INVALID_HANDLE)
      return false;
   long stamp = FileReadLong(handle);
   int size = (int)FileSize(handle) - 8;
   if(size <= 0)
   {
      FileClose(handle);
      return false;
   }
   uchar data[];
   ArrayResize(data, size);
   int read = (int)FileReadArray(handle, data, 0, size);
   FileClose(handle);
   if(read <= 0)
      return false;
   body = CharArrayToString(data, 0, read, CP_UTF8);
   long now = (long)TimeCurrent();
   if(stamp <= 0 || stamp > now)
      ageMinutes = 999999;
   else
      ageMinutes = (int)((now - stamp) / 60);
   return StringLen(body) > 2;
}

bool FfNewsSaveCache(const string body)
{
   int handle = FileOpen(FfNewsCacheFile(), FILE_WRITE | FILE_BIN | FILE_COMMON);
   if(handle == INVALID_HANDLE)
      return false;
   FileWriteLong(handle, (long)TimeCurrent());
   uchar data[];
   int n = StringToCharArray(body, data, 0, WHOLE_ARRAY, CP_UTF8);
   if(n > 0 && data[n - 1] == 0)
      n--;
   if(n > 0)
      FileWriteArray(handle, data, 0, n);
   FileClose(handle);
   return n > 0;
}

int FfNewsRequest(string &body, string &resultHeaders)
{
   uchar data[];
   uchar result[];
   int code = WebRequest("GET", FfNewsUrl(), "", 5000, data, result, resultHeaders);
   body = CharArrayToString(result);
   return code;
}

#endif // ABF_FF_NEWS_MQH
