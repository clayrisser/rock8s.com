# Shared helpers for the bats e2e suite. POSIX sh.
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "${BATS_TEST_DIRNAME:-${BATS_SUITE_DIRNAME:-$(dirname -- "$0")}}/.." && pwd)}"
E2E_PORT="${E2E_PORT:-3220}"
BASE_URL="http://127.0.0.1:$E2E_PORT"
PID_FILE="$PROJECT_ROOT/tests/.server.pid"
LOG_FILE="$PROJECT_ROOT/tests/.server.log"
export PROJECT_ROOT E2E_PORT BASE_URL PID_FILE LOG_FILE

fetch() {
	curl -fsS --max-time 20 "$BASE_URL$1"
}

status_of() {
	curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$BASE_URL$1"
}

# The page is client-rendered, so the copy only exists once the bundle has run.
# Pull the one JS chunk the built index.html loads and assert against that.
bundle() {
	curl -fsS --max-time 20 "$BASE_URL$(
		fetch / | grep -o 'src="/assets/[^"]*\.js"' | sed 's/src="//;s/"//' | head -1
	)"
}

find_chrome() {
	[ -n "$CHROME" ] && [ -x "$CHROME" ] && {
		echo "$CHROME"
		return 0
	}
	for c in \
		'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' \
		'/Applications/Chromium.app/Contents/MacOS/Chromium'; do
		[ -x "$c" ] && {
			echo "$c"
			return 0
		}
	done
	for c in chromium google-chrome google-chrome-stable chromium-browser; do
		command -v "$c" 2>/dev/null && return 0
	done
	return 1
}

# Renders the page the way a visitor would, so assertions can hit the real DOM
# rather than the empty #root the server sends.
rendered_dom() {
	"$(find_chrome)" --headless --disable-gpu --no-sandbox \
		--virtual-time-budget=8000 --dump-dom "$BASE_URL/" 2>/dev/null
}
