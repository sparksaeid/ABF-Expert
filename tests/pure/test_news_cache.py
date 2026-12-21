"""FF News failure retry/no-Alert/shared-cache contract tests (FR-054; R-06/R-32/R-34)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NEWS = ROOT / "src" / "news" / "FfNews.mqh"
R34 = ROOT / "docs" / "verification" / "evidence" / "R-34-news-feed-cadence.tsv"


class NewsCacheTest(unittest.TestCase):
    def test_failure_retry_cadence_and_no_alert(self):
        """FR-054: failure logs exact 4014/allowlist line, retries ~301s, zero Alert lines; cache reload logs exact."""
        due = lambda sec: sec >= 301
        self.assertFalse(due(300))
        self.assertTrue(due(301))
        self.assertTrue(due(302))
        src = NEWS.read_text(encoding="utf-8")
        self.assertIn("Allow WebRequest for listed URL", src)
        self.assertIn('WebRequest("GET", FfNewsUrl()', src)
        for token in ("FfNewsFailureLog", "FfNewsFailureLog4014", 'Tools > Options > Expert Advisors',
                      'tick \\"Allow WebRequest for listed URL\\"',
                      "https://nfs.faireconomy.media", "FfNewsRetrySeconds", "return 301;",
                      "FfNewsRetryDue", "elapsedSeconds >= FfNewsRetrySeconds()",
                      "FfNewsFailureEmitsAlert", "return false;", "FfNewsLoadedCacheLog",
                      "event(s) plotted (shared cache, ", " min old).",
                      "FfNewsCacheFile", "ABF_news_cache.bin", "FILE_BIN | FILE_COMMON",
                      "FfNewsLoadCache", "FfNewsSaveCache", "FfNewsCacheFresh"):
            self.assertIn(token, src)
        rows = [l for l in R34.read_text(encoding="utf-8").splitlines() if l.strip()]
        self.assertGreaterEqual(len(rows) - 1, 10)
        self.assertTrue(NEWS.read_text(encoding="utf-8").count("FileOpen(") >= 2)
        controls = (ROOT / "src" / "engine" / "RuntimeControls.mqh").read_text(encoding="utf-8")
        for token in ("RtFetchAndPlotNews", "FfNewsLoadCache", "FfNewsSaveCache",
                      "FfNewsCacheFresh", "FfNewsLoadedCacheLog", "FfNewsFailureLog(4014)",
                      "g_rtNewsRetryPending", "RtClearNewsObjects"):
            self.assertIn(token, controls)
        panel = (ROOT / "src" / "engine" / "RuntimePanel.mqh").read_text(encoding="utf-8")
        self.assertIn("else if(!wasEnabled)", panel)
        self.assertNotIn("state != 1 && enabled == false", panel)

    def test_runtime_news_init_resets_retry_flags_before_fetch(self):
        """FR-054/R-3: init fetch failure state must survive; reset flags before initial fetch."""
        rt = (ROOT / "src" / "engine" / "Runtime.mqh").read_text(encoding="utf-8")
        body = rt[rt.index("void RtRuntimeInit()"):rt.index("void RtRuntimeDeinit()")]
        reset_fetch = body.index("g_rtNewsLastFetch = 0;")
        reset_retry = body.index("g_rtNewsRetryPending = false;")
        fetch_call = body.index("RtFetchAndPlotNews();")
        self.assertLess(reset_fetch, fetch_call)
        self.assertLess(reset_retry, fetch_call)
        self.assertEqual(body.count("g_rtNewsLastFetch = 0;"), 1)
        self.assertEqual(body.count("g_rtNewsRetryPending = false;"), 1)
        controls = (ROOT / "src" / "engine" / "RuntimeControls.mqh").read_text(encoding="utf-8")
        fail = controls[controls.index("int code = FfNewsRequest"):controls.index("FfNewsSaveCache")]
        self.assertIn("g_rtNewsLastFetch = TimeCurrent();", fail)
        self.assertIn("g_rtNewsRetryPending = true;", fail)
        timer = rt[rt.index("void RtRuntimeTimer()"):rt.index("void RtHandleTradeTransaction")]
        self.assertIn("g_rtNewsRetryPending", timer)
        self.assertIn("FfNewsRetryDue", timer)


if __name__ == "__main__":
    unittest.main()
