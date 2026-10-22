#!/usr/bin/env bash

TITLE="Claude Code"
MSG="${1:-Islem tamamlandi!}"
SOUND="${2:-bell.oga}"

# DBus ve Wayland/Ses ortam değişkenlerini garantiye alalım
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"

# Verilen PID'den yukarı çıkıp ilk Alacritty penceresini sway'de urgent yap (Waybar'da kırmızı)
mark_alacritty_urgent() {
    local curr=$1
    while [ -n "$curr" ] && [ "$curr" -gt 1 ]; do
        if ps -p "$curr" -o comm= 2>/dev/null | grep -qi "alacritty"; then
            swaymsg "[pid=$curr] urgent enable" >/dev/null 2>&1
            return 0
        fi
        curr=$(ps -p "$curr" -o ppid= 2>/dev/null | tr -d ' ')
    done
    return 1
}

# tmux içindeyse: hangi oturum/pencere olduğunu bildirime ekle
if [ -n "${TMUX:-}" ] && [ -n "${TMUX_PANE:-}" ]; then
    WHERE=$(tmux display -p -t "$TMUX_PANE" '#S:#W' 2>/dev/null)
    [ -n "$WHERE" ] && TITLE="Claude Code · $WHERE"
fi

# 1. Mako Bildirimi Gönder
notify-send -a "Claude Code" -t 5000 -i utilities-terminal "$TITLE" "$MSG"

# 2. Ses Çal (Arka planda çalması için & eklendi)
SOUND_PATH="/usr/share/sounds/freedesktop/stereo/$SOUND"
if [ -f "$SOUND_PATH" ]; then
    pw-play "$SOUND_PATH" >/dev/null 2>&1 &
fi

# 3. İlgili pencereyi işaretle
if [ -n "${TMUX:-}" ] && [ -n "${TMUX_PANE:-}" ]; then
    # tmux: pane'e zil gönder → tmux durum çubuğunda o pencere kırmızı görünür
    tty=$(tmux display -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null)
    [ -w "$tty" ] && printf '\a' > "$tty"
    # Oturuma bağlı terminal(ler)i bul: süreç zinciri tmux sunucusuna çıktığı için client PID'inden başla
    session=$(tmux display -p -t "$TMUX_PANE" '#S' 2>/dev/null)
    for cpid in $(tmux list-clients -t "$session" -F '#{client_pid}' 2>/dev/null); do
        mark_alacritty_urgent "$cpid"
    done
else
    mark_alacritty_urgent "$PPID"
fi
