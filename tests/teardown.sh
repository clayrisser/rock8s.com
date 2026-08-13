#!/bin/sh
. "$(dirname -- "$0")/helper.sh"

[ -n "$KEEP_STACK" ] && exit 0

if [ -f "$PID_FILE" ]; then
	pid=$(cat "$PID_FILE")
	kill -- "-$pid" 2>/dev/null || kill "$pid" 2>/dev/null || true
	rm -f "$PID_FILE"
fi

i=0
while curl -s -o /dev/null --max-time 2 "$BASE_URL/" && [ "$i" -lt 15 ]; do
	i=$((i + 1))
	sleep 1
done
rm -f "$LOG_FILE"
