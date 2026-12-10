// AbfCaptureEA.mq5 — timer-driven capture EA (file-triggered).
//
// Attach to any chart EXCEPT the reference expert's chart. Automation
// creates MQL5\Files\ABF_Capture\trigger.txt containing "<seq>|<capture_id>".
// The EA then dumps every open chart into
// MQL5\Files\ABF_Capture\<InpSessionId>\ and writes done_<seq>.txt.
#property copyright "ABF Expert evidence capture"
#property version "1.00"

#include "CaptureDump.mqh"

input string InpSessionId  = "CAP-20261210-001";
input int    InpBarsCount  = 5000;
input string InpTriggerFile = "ABF_Capture\\trigger.txt";

string CapFolder()
{
   return "ABF_Capture\\" + InpSessionId;
}

void CapDumpAllCharts(const string capture_id)
{
   const string folder = CapFolder();
   long chart_id = ChartFirst();
   int dumped = 0;
   while (chart_id >= 0)
   {
      const string tag = capture_id + "_chart" + IntegerToString(chart_id);
      if (CapDumpChart(chart_id, folder, tag, InpBarsCount))
         dumped++;
      chart_id = ChartNext(chart_id);
   }
   PrintFormat("capture %s done, charts dumped: %d", capture_id, dumped);
}

int OnInit()
{
   FolderCreate(CapFolder());
   EventSetTimer(1);
   PrintFormat("AbfCaptureEA ready, session=%s trigger=%s", InpSessionId, InpTriggerFile);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
}

void OnTimer()
{
   if (!FileIsExist(InpTriggerFile))
      return;

   const int handle = FileOpen(InpTriggerFile, FILE_READ | FILE_TXT | FILE_ANSI);
   if (handle == INVALID_HANDLE)
      return;
   string content = FileReadString(handle);
   FileClose(handle);
   StringTrimLeft(content);
   StringTrimRight(content);
   if (content == "")
      return;

   string parts[];
   const int n = StringSplit(content, '|', parts);
   const string seq = (n > 0) ? parts[0] : "0";
   const string capture_id = (n > 1 && parts[1] != "") ? parts[1] : ("seq" + seq);

   CapDumpAllCharts(capture_id);

   const string done_name = "ABF_Capture\\done_" + seq + ".txt";
   const int done = FileOpen(done_name, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if (done != INVALID_HANDLE)
   {
      FileWriteString(done, capture_id + "\n" + TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS) + "\n");
      FileClose(done);
   }
   FileDelete(InpTriggerFile);
}
