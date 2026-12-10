// AbfCaptureScript.mq5 — one-shot capture script (manual fallback).
//
// Run it on the reference chart (Navigator double-click while that chart
// is active). It dumps its own chart once into
// MQL5\Files\ABF_Capture\<InpSessionId>\ with tag InpCaptureId.
#property copyright "ABF Expert evidence capture"
#property version "1.00"

#include "CaptureDump.mqh"

input string InpSessionId = "CAP-20261210-001";
input string InpCaptureId = "CAP-20261210-001-C001";
input int    InpBarsCount = 5000;

void OnStart()
{
   const string folder = "ABF_Capture\\" + InpSessionId;
   const bool ok = CapDumpChart(ChartID(), folder, InpCaptureId, InpBarsCount);
   PrintFormat("AbfCaptureScript capture=%s ok=%s", InpCaptureId, ok ? "true" : "false");
}
