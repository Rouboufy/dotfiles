#!/bin/sh
# swaybar status line: battery, network, clock.
# Battery and network are re-read every 5 seconds; the clock ticks each second.

# Nerd Font glyphs, written as octal escapes so this file stays ASCII.
bat_charging=$(printf '\357\203\247')  # U+F0E7 bolt
bat_full=$(printf '\357\211\200')      # U+F240 battery full
bat_high=$(printf '\357\211\201')      # U+F241 battery three quarters
bat_mid=$(printf '\357\211\202')       # U+F242 battery half
bat_low=$(printf '\357\211\203')       # U+F243 battery quarter
bat_empty=$(printf '\357\211\204')     # U+F244 battery empty
wifi_icon=$(printf '\357\207\253')     # U+F1EB wifi
warn_icon=$(printf '\357\201\261')     # U+F071 warning

battery_segment() {
    for bat in /sys/class/power_supply/BAT*; do
        [ -r "$bat/capacity" ] || continue
        capacity=$(cat "$bat/capacity")
        state=$(cat "$bat/status" 2>/dev/null)

        if [ "$state" = "Charging" ]; then
            icon=$bat_charging
        elif [ "$capacity" -ge 90 ]; then
            icon=$bat_full
        elif [ "$capacity" -ge 65 ]; then
            icon=$bat_high
        elif [ "$capacity" -ge 40 ]; then
            icon=$bat_mid
        elif [ "$capacity" -ge 15 ]; then
            icon=$bat_low
        else
            icon=$bat_empty
        fi

        printf '%s %s%%' "$icon" "$capacity"
        return
    done

    printf 'AC'
}

network_segment() {
    ssid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null |
               awk -F: '$1 == "yes" { print $2; exit }')

    if [ -n "$ssid" ]; then
        printf '%s %s' "$wifi_icon" "$ssid"
    elif nmcli -t -f DEVICE,TYPE,STATE device status 2>/dev/null |
             grep -q ':ethernet:connected'; then
        printf 'ethernet'
    else
        printf '%s offline' "$warn_icon"
    fi
}

battery=''
network=''
tick=0

while :; do
    if [ $((tick % 5)) -eq 0 ]; then
        battery=$(battery_segment)
        network=$(network_segment)
    fi

    printf '%s  %s  %s\n' "$battery" "$network" "$(date +'%a %d %b  %H:%M:%S')"
    tick=$((tick + 1))
    sleep 1
done
