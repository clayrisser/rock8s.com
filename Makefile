.POSIX:
export ROOTDIR ?= $(eval ROOTDIR := $(shell git rev-parse --show-toplevel))$(ROOTDIR)
include $(ROOTDIR)/make.mk

.DEFAULT_GOAL := build

ASDF_VERSION ?= v0.18.0

.PHONY: prepare prepare/asdf prepare/cloc
prepare: sudo
	@command -v asdf >/dev/null 2>&1 || $(MAKE) prepare/asdf
	@command -v cloc >/dev/null 2>&1 || $(MAKE) prepare/cloc
	@awk '!/^#/ && NF {print $$1}' .tool-versions | \
		while read t; do asdf plugin add "$$t" 2>/dev/null || true; done
	@rcfile=$$(mktemp); \
		{ asdf install 2>&1; echo $$? >$$rcfile; } | grep --line-buffered -v 'is already installed' || true; \
		rc=$$(cat $$rcfile); rm -f $$rcfile; exit $$rc
	@$(PNPM) install
prepare/asdf:
	@command -v brew >/dev/null 2>&1 && brew install asdf || { \
		o=$$(uname | tr A-Z a-z); a=$$(uname -m | sed 's/x86_64/amd64/;s/aarch64/arm64/'); \
		curl -fsSL "https://github.com/asdf-vm/asdf/releases/download/$(ASDF_VERSION)/asdf-$(ASDF_VERSION)-$$o-$$a.tar.gz" \
			| $(SUDO) tar -xz -C /usr/local/bin asdf; \
	}
prepare/cloc:
	@$(PKG_INSTALL) cloc

# asdf is deliberately not in this list. It's how `prepare` gets the toolchain
# onto a dev machine, not something the project needs at run time — a CI image
# that already ships node and friends should pass this gate.
.PHONY: configure
configure:
	@for cmd in node $(PNPM) $(BATS) $(SHFMT) $(CLOC) jq; do \
		command -v $$cmd >/dev/null 2>&1 || { echo "$$cmd is missing, run \`make prepare\`"; exit 1; }; \
	done

.PHONY: dep
dep: configure
	@$(PNPM) install

.PHONY: build
build: dep
	@$(VITE) build

.PHONY: serve
serve: dep
	@$(VITE) preview --port $(WEB_PORT)

.PHONY: dev
dev: dep
	@$(VITE) --port $(WEB_PORT)

# Shared by format and lint.
_SHFILES = $(GIT) ls-files -z '*.sh' '*.bats'

.PHONY: format
format: dep
	@$(OXFMT) .
	@$(_SHFILES) | xargs -0 $(SHFMT) -w

.PHONY: lint
lint: dep
	@$(OXLINT) .
	@$(OXFMT) --check .
	@$(_SHFILES) | xargs -0 $(SHFMT) -d

.PHONY: test/e2e
test/e2e: build
	@cd tests && export PROJECT_ROOT=$(ROOTDIR) && \
		trap './teardown.sh' EXIT INT TERM; \
		./setup.sh && $(BATS) .

.PHONY: count
count: configure
	@$(GIT) ls-files | xargs $(CLOC)

.PHONY: clean
clean:
	@rm -rf dist $(MAKEDIR)

.PHONY: purge
purge: clean
	@$(GIT) clean -fxd
