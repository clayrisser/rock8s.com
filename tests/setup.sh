#!/bin/sh
set -e
. "$(dirname -- "$0")/helper.sh"

if curl -s -o /dev/null --max-time 2 "$BASE_URL/"; then
	echo "port $E2E_PORT is already serving something — stop it before running the suite" >&2
	exit 1
fi

cd "$PROJECT_ROOT"
# Job control puts the server in its own process group so teardown can signal
# the whole tree, not just the launcher.
set -m
./node_modules/.bin/vite preview --port "$E2E_PORT" >"$LOG_FILE" 2>&1 &
echo $! >"$PID_FILE"
set +m

i=0
while [ "$i" -lt 60 ]; do
	if curl -s -o /dev/null --max-time 2 "$BASE_URL/"; then
		echo "site is up on $BASE_URL"
		exit 0
	fi
	i=$((i + 1))
	sleep 1
done

echo "site did not come up on $BASE_URL within 60s" >&2
cat "$LOG_FILE" >&2
exit 1
