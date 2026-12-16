// ABF Expert - SCREENSHOT journal toggle and delayed entry/exit capture (FR-055; C129/R-04).
#ifndef ABF_SCREENSHOT_JOURNAL_MQH
#define ABF_SCREENSHOT_JOURNAL_MQH

#include "../core/Inputs.mqh"

string ScreenshotFolder()
{
   return InpShotFolder;
}

int ScreenshotDelayMs()
{
   return InpShotDelayMs;
}

bool ScreenshotToggleProducesFile()
{
   return false; // C129: toggling alone creates no file/log
}

string ScreenshotTimestamp(const datetime t)
{
   MqlDateTime dt;
   TimeToStruct(t, dt);
   return StringFormat("%04d%02d%02d_%02d%02d%02d", dt.year, dt.mon, dt.day, dt.hour, dt.min, dt.sec);
}

string ScreenshotFileName(const string symbol, const string tf, const datetime t,
                          const string entryOrExit, const string sideOrOutcome, const ulong ticket)
{
   return symbol + "_" + tf + "_" + ScreenshotTimestamp(t) + "_" + entryOrExit + "_" +
          sideOrOutcome + "_" + IntegerToString((long)ticket) + ".png";
}

string ScreenshotLogLine(const string folder, const string fileName)
{
   return "ABF Expert screenshot saved: " + folder + "\\" + fileName;
}

bool ScreenshotCapture(const long chartId, const string fileName)
{
   return ChartScreenShot(chartId, ScreenshotFolder() + "\\" + fileName, 1920, 1080);
}

#endif // ABF_SCREENSHOT_JOURNAL_MQH
