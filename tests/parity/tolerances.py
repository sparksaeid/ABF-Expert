"""Fixture-parity tolerances and object comparator (FR-TST-001, FR-TST-004).

Default FR-TST-001 contract: object names/types exact; times bar-exact; prices within
1 tick; colors/fonts/styles exact; texts exact after masking license/countdown values.
Feature plans may override tolerances only where recorded before implementation.
"""
import re
from collections import defaultdict

# Default evidence context XAUUSD_l: 100 points = 1.00 price -> point/tick 0.01.
# shortcut: default tick_size 0.01 for XAUUSD_l; load symbol tick from MT5 when harness ingests live exports.
DEFAULT_TOLERANCES = {
    "tick_size": 0.01,
    "price_ticks": 1,
    "mask_license": True,
    "mask_countdown": True,
    "mask_candle_timer": True,
}
LICENSE_RE = re.compile(r"License:[^\n]*", re.IGNORECASE)
COUNTDOWN_RE = re.compile(r"(closes in\s+)\d+:\d{2}")
CANDLE_TIMER_RE = re.compile(r"(Candle\s+)\d{2}:\d{2}")


def mask_text(text, tolerances=None):
    if not isinstance(text, str):
        return text
    tol = {**DEFAULT_TOLERANCES, **(tolerances or {})}
    out = text
    if tol.get("mask_license", True):
        out = LICENSE_RE.sub("License: <redacted>", out)
    if tol.get("mask_countdown", True):
        out = COUNTDOWN_RE.sub(r"\1<masked>", out)
    if tol.get("mask_candle_timer", True):
        out = CANDLE_TIMER_RE.sub(r"\1<masked>", out)
    return out


def price_close(expected, actual, tolerances=None):
    tol = {**DEFAULT_TOLERANCES, **(tolerances or {})}
    limit = float(tol.get("price_ticks", 1)) * float(tol.get("tick_size", 0.01))
    return abs(float(expected) - float(actual)) <= limit + 1e-9


def _index(objects):
    by_name = defaultdict(list)
    for obj in objects:
        by_name[obj.get("name")].append(obj)
    for name in by_name:
        by_name[name].sort(key=lambda o: repr(sorted(o.items())))
    return by_name


def compare_objects(expected, actual, tolerances=None):
    tol = {**DEFAULT_TOLERANCES, **(tolerances or {})}
    diffs = []
    exp_idx, act_idx = _index(expected), _index(actual)
    for name in sorted(set(exp_idx) | set(act_idx)):
        exp_list, act_list = exp_idx.get(name, []), act_idx.get(name, [])
        if len(exp_list) != len(act_list):
            diffs.append(f"name={name}: count expected {len(exp_list)} actual {len(act_list)}")
            continue
        for pos, (exp, act) in enumerate(zip(exp_list, act_list)):
            tag = f"name={name}[{pos}]"
            for field in ("type", "time1", "time2", "style", "width", "color", "font"):
                if exp.get(field) != act.get(field):
                    diffs.append(f"{tag}: {field} expected {exp.get(field)!r} actual {act.get(field)!r}")
            exp_text = mask_text(exp.get("text", ""), tol)
            act_text = mask_text(act.get("text", ""), tol)
            if exp_text != act_text:
                diffs.append(f"{tag}: text expected {exp_text!r} actual {act_text!r}")
            for field in ("price1", "price2"):
                ev, av = exp.get(field), act.get(field)
                if ev is None and av is None:
                    continue
                if ev is None or av is None:
                    diffs.append(f"{tag}: {field} missing in one dump")
                    continue
                try:
                    if not price_close(ev, av, tol):
                        diffs.append(f"{tag}: {field} expected {ev} actual {av} outside 1 tick")
                except (TypeError, ValueError):
                    if ev != av:
                        diffs.append(f"{tag}: {field} expected {ev!r} actual {av!r}")
            known = {"name", "type", "time1", "time2", "style", "width", "color", "font",
                     "text", "price1", "price2"}
            for field in sorted((set(exp) | set(act)) - known):
                if exp.get(field) != act.get(field):
                    diffs.append(f"{tag}: {field} expected {exp.get(field)!r} actual {act.get(field)!r}")
    return diffs
