#!/bin/bash

ALERT_INTERVAL=$((20 * 60))  # 20 minutes in seconds
IDLE_THRESHOLD=60             # treat screen as inactive if idle > 60s
CHECK_INTERVAL=10             # poll every 10 seconds

active_seconds=0
last_check=$(date +%s)

show_reminder() {
    osascript << 'APPLESCRIPT'
display alert "Eye Break - 20 min reached" message "Look at something 20 feet away for 20 seconds to rest your eyes." as critical buttons {"OK, Taking a Break!"} giving up after 30
APPLESCRIPT
}

get_idle_seconds() {
    ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print int($NF/1000000000); exit}'
}

while true; do
    sleep "$CHECK_INTERVAL"

    now=$(date +%s)
    elapsed=$((now - last_check))
    last_check=$now

    idle=$(get_idle_seconds)
    idle=${idle:-0}

    if [ "$idle" -lt "$IDLE_THRESHOLD" ]; then
        active_seconds=$((active_seconds + elapsed))

        if [ "$active_seconds" -ge "$ALERT_INTERVAL" ]; then
            show_reminder
            active_seconds=0
        fi
    else
        # Screen idle or locked — reset the active counter
        active_seconds=0
    fi
done
