#!/usr/bin/env bash

TITLE="Claude Code"
MSG="${1:-Islem tamamlandi!}"
SOUND="${2:-bell.oga}"

# DBus ve Wayland/Ses ortam değişkenlerini garantiye alalım
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"

# Verilen PID'den yukarı çıkıp ilk Alacritty penceresini sway'de urgent yap (Waybar'da kırmızı)
# Bulunan pencereyi WIN'e yazar (bildirime tıklanınca odaklamak için)
WIN=
mark_alacritty_urgent() {
    local curr=$1
    while [ -n "$curr" ] && [ "$curr" -gt 1 ]; do
        if ps -p "$curr" -o comm= 2>/dev/null | grep -qi "alacritty"; then
            swaymsg "[pid=$curr] urgent enable" >/dev/null 2>&1
            WIN=$curr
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

# 1. Ses Çal (Arka planda çalması için & eklendi)
SOUND_PATH="/usr/share/sounds/freedesktop/stereo/$SOUND"
if [ -f "$SOUND_PATH" ]; then
    pw-play "$SOUND_PATH" >/dev/null 2>&1 &
fi

# 2. İlgili pencereyi işaretle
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

# 3. Mako bildirimi; tıklanırsa o pencereye (ve tmux'ta o pane'e) geç.
# notify-send tıklamayı beklediği için arka planda; hook hemen döner.
(
    act=$(notify-send -a "Claude Code" -t 5000 -i utilities-terminal -A default=Odakla "$TITLE" "$MSG")
    [ "$act" = default ] || exit 0
    [ -n "${TMUX_PANE:-}" ] && tmux select-window -t "$TMUX_PANE" \; select-pane -t "$TMUX_PANE" 2>/dev/null
    [ -n "$WIN" ] && swaymsg "[pid=$WIN] focus" >/dev/null 2>&1
) </dev/null >/dev/null 2>&1 &
