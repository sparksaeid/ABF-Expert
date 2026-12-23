// ABF Expert - Sessions bands/countdown names, offsets and color contract (FR-051; R-23).
#ifndef ABF_SESSIONS_MQH
#define ABF_SESSIONS_MQH

#include "../core/Inputs.mqh"
#include "../core/TimeMath.mqh"

int SessionCount()
{
   return 3; // Tokyo/London/NY
}

int SessionDayOffsetMin()
{
   return -3;
}

int SessionDayOffsetMax()
{
   return 9;
}

int SessionBandCount()
{
   return (SessionDayOffsetMax() - SessionDayOffsetMin() + 1) * SessionCount(); // 39
}

string SessionBandName(const int dayOffset, const int sessionIndex)
{
   return "PP_SESS_" + IntegerToString(dayOffset) + "_" + IntegerToString(sessionIndex);
}

long SessionBandColor(const int sessionIndex)
{
   if(sessionIndex == 0)
      return 16441037;
   if(sessionIndex == 1)
      return 14216395;
   return 12903162;
}

string SessionCountdownName()
{
   return "DDH_SESS";
}

string SessionWindowText(const int sessionIndex, const int remainingSeconds)
{
   return SessionCountdownText(sessionIndex == 0 ? "Tokyo" : (sessionIndex == 1 ? "London" : "New York"),
                               remainingSeconds);
}

int SessionRemainingSeconds(const int sessionIndex, const int serverNowSeconds)
{
   int closeInput = InpTokyoClose;
   if(sessionIndex == 1)
      closeInput = InpLondonClose;
   else if(sessionIndex == 2)
      closeInput = InpNYClose;
   int closeMinutes = SessionServerCloseMinutes(sessionIndex, closeInput, InpSessionLocalDST);
   int closeSeconds = closeMinutes * 60;
   int diff = closeSeconds - serverNowSeconds;
   if(diff < 0)
      diff += 86400;
   return diff;
}

bool SessionCountdownVisible(const int sessionIndex, const int serverNowSeconds)
{
   if(!InpSessionCountdown)
      return false;
   int remainingSeconds = SessionRemainingSeconds(sessionIndex, serverNowSeconds);
   if(remainingSeconds <= 0)
      return false;
   return ShouldShowCountdown(remainingSeconds, InpSessionCountdownMin);
}

#endif // ABF_SESSIONS_MQH
