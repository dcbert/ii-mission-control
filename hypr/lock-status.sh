#!/bin/sh
# Prints one reading for the lock screen.
case "$1" in
date)
    printf '<span letter_spacing="%s">%s</span>\n' "${2:-4000}" "$(date +'%A %d %B' | tr '[:lower:]' '[:upper:]')" ;;
uptime)
    awk '{ s = int($1); d = int(s / 86400); if (d) printf "T+%dD ", d; else printf "T+"
           printf "%02d:%02d:%02d\n", s % 86400 / 3600, s % 3600 / 60, s % 60 }' /proc/uptime ;;
cpu)
    for sensor in coretemp k10temp zenpower cpu_thermal; do
        for dir in /sys/class/hwmon/hwmon*; do
            [ "$(cat "$dir/name" 2>/dev/null)" = "$sensor" ] && [ -r "$dir/temp1_input" ] || continue
            awk '{ printf "%d °C\n", $1 / 1000 }' "$dir/temp1_input"
            exit
        done
    done
    awk '{ print "LOAD " $1 }' /proc/loadavg ;;
memory)
    awk '/^MemTotal/ { t = $2 } /^MemAvailable/ { a = $2 } END { printf "%.1f GB\n", (t - a) / 1048576 }' /proc/meminfo ;;
disk)
    df -B1 --output=avail / | awk 'NR == 2 { printf "%d GB FREE\n", $1 / 1073741824 }' ;;
power)
    for dir in /sys/class/power_supply/*; do
        [ "$(cat "$dir/type" 2>/dev/null)" = Battery ] && [ "$(cat "$dir/scope" 2>/dev/null)" != Device ] || continue
        [ -r "$dir/capacity" ] || continue
        status=$(cat "$dir/status" 2>/dev/null)
        [ "$status" = Charging ] && note=" CHARGING"
        echo "$(cat "$dir/capacity")%${note:-}"
        exit
    done
    echo "MAINS" ;;
esac
