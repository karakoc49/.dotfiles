#!/bin/sh
# Pil düşükken mako üzerinden uyarı (systemd user timer ile her dakika çalışır)
bat=/sys/class/power_supply/BAT0
cap=$(cat "$bat/capacity"); st=$(cat "$bat/status")
[ "$st" = Discharging ] || exit 0
if [ "$cap" -le 7 ]; then
    notify-send -u critical -i battery-empty "Pil %$cap" "Hemen şarja tak — birazdan uyku/hazırda bekletme"
elif [ "$cap" -le 15 ]; then
    notify-send -u critical -i battery-caution "Pil kritik: %$cap" "Şarj cihazını tak"
elif [ "$cap" -le 25 ] && [ "$cap" -ge 24 ]; then
    notify-send -u normal -i battery-low "Pil düşük: %$cap"
fi
