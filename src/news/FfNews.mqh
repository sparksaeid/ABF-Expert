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

int FfNewsRequest(string &body, string &resultHeaders)
{
   uchar data[];
   uchar result[];
   int code = WebRequest("GET", FfNewsUrl(), "", 5000, data, result, resultHeaders);
   body = CharArrayToString(result);
   return code;
}

#endif // ABF_FF_NEWS_MQH
