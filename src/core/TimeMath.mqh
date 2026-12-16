// ABF Expert - pure server-time/countdown helpers (NFR-004, FR-TST-002; R-23 derivation).
// Bounded to the observed December/server UTC+2 reference values in tests; session feature
// may extend offset mapping only with evidence.
#ifndef ABF_TIME_MATH_MQH
#define ABF_TIME_MATH_MQH

// Local wall-clock minutes -> server minutes for the observed offset; 1440 means next-day 00:00.
int LocalToServerMinutes(int localMinutes, int offsetMinutes)
{
   return localMinutes + offsetMinutes;
}

// R-23: InpSessionLocalDST=false moves closes one hour earlier while opens stay unchanged.
int AdjustCloseForLocalDst(int serverCloseMinutes, bool localDst)
{
   if(localDst)
      return serverCloseMinutes;
   return serverCloseMinutes - 60;
}

// R-23: countdown shows when remaining minutes <= threshold minutes.
bool ShouldShowCountdown(int remainingSeconds, int thresholdMinutes)
{
   if(remainingSeconds < 0)
      remainingSeconds = 0;
   return remainingSeconds <= thresholdMinutes * 60;
}

// R-23 exact format: "<Session> closes in  MM:SS" (two spaces after "in", minutes uncapped).
string SessionCountdownText(string sessionName, int remainingSeconds)
{
   if(remainingSeconds < 0)
      remainingSeconds = 0;
   int minutes = remainingSeconds / 60;
   int seconds = remainingSeconds % 60;
   return StringFormat("%s closes in  %02d:%02d", sessionName, minutes, seconds);
}

#endif // ABF_TIME_MATH_MQH
