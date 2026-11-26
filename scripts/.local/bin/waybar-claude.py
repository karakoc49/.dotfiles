#!/usr/bin/env python3
import os
import json
import time
import urllib.request
from datetime import datetime, timedelta, timezone

CONFIG_FILE = os.path.expanduser("~/.config/claude-usage/config.json")
CACHE_FILE = "/tmp/waybar_claude_usage_cache.json"
CACHE_TTL = 60

# Font Awesome 7 Brands ile resmi Claude logosu
CLAUDE_ICON = "<span face='Font Awesome 7 Brands' color='#d97757'>\ue861</span>"


def load_config():
    if not os.path.exists(CONFIG_FILE):
        return None
    try:
        with open(CONFIG_FILE, "r") as f:
            return json.load(f)
    except Exception:
        return None


def fetch_usage_from_api(session_key, org_id):
    url = f"https://claude.ai/api/organizations/{org_id}/usage"
    req = urllib.request.Request(
        url,
        headers={
            "Cookie": f"sessionKey={session_key}",
            "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36",
            "Accept": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=5) as response:
        return json.loads(response.read().decode("utf-8"))


def get_usage():
    if os.path.exists(CACHE_FILE):
        try:
            mtime = os.path.getmtime(CACHE_FILE)
            if time.time() - mtime < CACHE_TTL:
                with open(CACHE_FILE, "r") as f:
                    return json.load(f)
        except Exception:
            pass

    cfg = load_config()
    if not cfg or not cfg.get("session_key") or not cfg.get("org_id"):
        return None

    try:
        data = fetch_usage_from_api(cfg["session_key"], cfg["org_id"])
        with open(CACHE_FILE, "w") as f:
            json.dump(data, f)
        return data
    except Exception:
        if os.path.exists(CACHE_FILE):
            try:
                with open(CACHE_FILE, "r") as f:
                    return json.load(f)
            except Exception:
                pass
        return None


DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


def parse_time(iso):
    if not iso:
        return None
    try:
        # En yakın dakikaya yuvarla (API bazen 13:59:59 döndürüyor)
        t = datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone()
        return (t + timedelta(seconds=30)).replace(second=0, microsecond=0)
    except Exception:
        return None


def time_left(t):
    """Time left: '2h 15m', '3d 4h', '40m'."""
    if not t:
        return ""
    mins = int((t - datetime.now(timezone.utc)).total_seconds() // 60)
    if mins <= 0:
        return ""
    days, rem = divmod(mins, 1440)
    hours, mins = divmod(rem, 60)
    if days:
        return f"{days}d {hours}h"
    if hours:
        return f"{hours}h {mins}m"
    return f"{mins}m"


def reset_text(t):
    """e.g. 'today 15:30 (in 2h 15m)', 'Tue 24 Nov 17:00 (in 6d 2h)'."""
    left = time_left(t)
    if not left:
        return ""
    today = datetime.now().astimezone().date()
    if t.date() == today:
        day = "today"
    elif (t.date() - today).days == 1:
        day = "tomorrow"
    else:
        day = f"{DAYS[t.weekday()]} {t.day} {MONTHS[t.month - 1]}"
    return f"resets {day} {t:%H:%M} (in {left})"


def main():
    data = get_usage()

    if not data or "five_hour" not in data:
        print(
            json.dumps(
                {
                    "text": f"{CLAUDE_ICON} Auth Err",
                    "tooltip": "Could not reach the Claude API. Check sessionKey and org_id.",
                    "class": "critical",
                }
            )
        )
        return

    raw_5h = data.get("five_hour", {}).get("utilization", 0)
    pct_5h = int(raw_5h * 100) if raw_5h <= 1.0 else int(raw_5h)

    raw_7d = data.get("seven_day", {}).get("utilization", 0)
    pct_7d = int(raw_7d * 100) if raw_7d <= 1.0 else int(raw_7d)

    reset_5h = parse_time(data.get("five_hour", {}).get("resets_at"))
    left = time_left(reset_5h)
    reset_str = f" 󱫡 {left}" if left else ""

    status_class = "normal"
    if pct_5h >= 75:
        status_class = "warning"
    if pct_5h >= 90:
        status_class = "critical"

    # Satırlar: (ad, yüzde, sıfırlanma zamanı). Modele özel haftalık limitler
    # (ör. Fable) yalnızca "limits" listesinde weekly_scoped olarak geliyor.
    rows = [
        ("Session (5h)", pct_5h, reset_5h),
        ("Weekly · all", pct_7d, parse_time(data.get("seven_day", {}).get("resets_at"))),
    ]
    for lim in data.get("limits") or []:
        if lim.get("kind") != "weekly_scoped":
            continue
        model = ((lim.get("scope") or {}).get("model") or {}).get("display_name")
        if model and lim.get("percent") is not None:
            rows.append((f"Weekly · {model}", lim["percent"], parse_time(lim.get("resets_at"))))

    width = max(len(name) for name, _, _ in rows)
    lines = []
    for name, pct, reset in rows:
        when = reset_text(reset)
        lines.append(f"{name.ljust(width)}  {str(pct) + '%':>4}" + (f"  {when}" if when else ""))

    out = {
        "text": f"{CLAUDE_ICON} {pct_5h}%{reset_str}",
        "tooltip": "<tt>" + "\n".join(lines) + "</tt>",
        "percentage": pct_5h,
        "class": status_class,
    }

    print(json.dumps(out))


if __name__ == "__main__":
    main()
