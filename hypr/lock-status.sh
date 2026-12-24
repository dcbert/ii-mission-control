#!/bin/sh
# Prints one reading for the lock screen.
case "$1" in
date)
    printf '<span letter_spacing="%s">%s</span>\n' "${2:-4000}" "$(date +'%A %d %B' | tr '[:lower:]' '[:upper:]')" ;;
uptime)
    # D-DIN digits differ in width, so each gets the spacing it lacks. Widths are in em.
    awk -v size="${2:-20}" 'BEGIN { split(".493 .329 .468 .495 .499 .484 .494 .431 .512 .494", width, " ") }
        { s = int($1); d = int(s / 86400)
          text = (d ? d "D " : "") sprintf("%02d:%02d:%02d", s % 86400 / 3600, s % 3600 / 60, s % 60)
          out = "T+"
          for (i = 1; i <= length(text); i++) {
              c = substr(text, i, 1)
              if (c ~ /[0-9]/) out = out sprintf("<span letter_spacing=\"%d\">%s</span>", (.512 - width[c + 1]) * size * 1024, c)
              else out = out c
          }
          print out }' /proc/uptime ;;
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
