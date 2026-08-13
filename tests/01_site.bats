#!/usr/bin/env bats
load helper.sh

# rock8s.com is a client-rendered single page, so the served HTML is an empty
# #root. The static assertions pin the shell and the assets; the rendered ones
# drive a real browser so the headline and links are checked as a visitor sees
# them.

@test "the build produced an index and a hashed bundle" {
	[ -f "$PROJECT_ROOT/dist/index.html" ]
	run sh -c 'ls "$PROJECT_ROOT"/dist/assets/*.js | wc -l'
	[ "$(echo "$output" | tr -d '[:space:]')" -ge 1 ]
	run sh -c 'ls "$PROJECT_ROOT"/dist/assets/*.css | wc -l'
	[ "$(echo "$output" | tr -d '[:space:]')" -ge 1 ]
}

@test "the build inlined the webfonts and the hero image" {
	run sh -c 'ls "$PROJECT_ROOT"/dist/assets/*.ttf | wc -l'
	[ "$(echo "$output" | tr -d '[:space:]')" -eq 6 ]
	run sh -c 'ls "$PROJECT_ROOT"/dist/assets/*.jpeg | wc -l'
	[ "$(echo "$output" | tr -d '[:space:]')" -ge 1 ]
}

@test "the page serves 200" {
	[ "$(status_of /)" = "200" ]
}

@test "the page declares its title, favicon and manifest" {
	run fetch /
	[ "$status" -eq 0 ]
	echo "$output" | grep -q '<title>rock8s'
	echo "$output" | grep -q 'rel="icon" href="/favicon.png"'
	echo "$output" | grep -q 'rel="apple-touch-icon"'
	echo "$output" | grep -q 'rel="manifest" href="/manifest.json"'
}

@test "every static file the head references resolves" {
	for path in /favicon.png /apple-touch-icon.png /manifest.json /robots.txt; do
		[ "$(status_of "$path")" = "200" ] || {
			echo "$path returned $(status_of "$path")"
			return 1
		}
	done
}

@test "the manifest names the site, not the scaffold" {
	run fetch /manifest.json
	[ "$status" -eq 0 ]
	echo "$output" | grep -q '"name": "rock8s"'
	! echo "$output" | grep -q 'Create React App'
}

@test "the bundle carries the headline copy" {
	run bundle
	[ "$status" -eq 0 ]
	echo "$output" | grep -q 'A kubernetes cluster powered by Rancher, OLM and Kops'
	echo "$output" | grep -q 'Join the Discord'
}

@test "the served html has no http-only references" {
	run fetch /
	[ "$status" -eq 0 ]
	! echo "$output" | grep -oE '(src|href)="http://[^"]*"'
}

@test "the rendered page shows the headline and tagline" {
	find_chrome >/dev/null || skip "no chrome or chromium on PATH"
	run rendered_dom
	[ "$status" -eq 0 ]
	echo "$output" | grep -q '<h1[^>]*>rock8s</h1>'
	echo "$output" | grep -q 'A kubernetes cluster powered by Rancher, OLM and Kops'
	echo "$output" | grep -q '>Join the Discord<'
	echo "$output" | grep -q '>BitSpur</a>'
}

@test "the rendered page shows all four social links" {
	find_chrome >/dev/null || skip "no chrome or chromium on PATH"
	run rendered_dom
	[ "$status" -eq 0 ]
	for href in \
		'https://discord.gg/' \
		'https://twitter.com/' \
		'https://github.com/clayrisser/rock8s' \
		'https://gitlab.com/bitspur/rock8s/rock8s'; do
		echo "$output" | grep -q "href=\"$href" || {
			echo "missing link: $href"
			return 1
		}
	done
	[ "$(echo "$output" | grep -o '<svg' | wc -l | tr -d '[:space:]')" -ge 4 ]
}

@test "the rendered page loaded its stylesheet" {
	find_chrome >/dev/null || skip "no chrome or chromium on PATH"
	run rendered_dom
	[ "$status" -eq 0 ]
	echo "$output" | grep -q 'class="card"'
	echo "$output" | grep -qE '<link[^>]*rel="stylesheet"[^>]*href="/assets/'
}
