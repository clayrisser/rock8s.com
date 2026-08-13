MAKEFLAGS += --no-print-directory

MAKEDIR := $(ROOTDIR)/node_modules/.make
MARKERS := $(MAKEDIR)/markers

-include $(MAKEDIR)/env.mk

# Recipes spawn fresh non-interactive shells that don't source ~/.zshrc, so the
# asdf shim dir isn't on PATH unless we add it here.
export PATH := $(or $(ASDF_DATA_DIR),$(HOME)/.asdf)/shims:$(PATH)

GIT ?= git
PNPM ?= pnpm
BATS ?= bats
SHFMT ?= shfmt
CLOC ?= cloc
VITE ?= $(PNPM) exec vite
OXFMT ?= $(PNPM) exec oxfmt
OXLINT ?= $(PNPM) exec oxlint

SUDO ?= $(eval SUDO := $(shell command -v sudo >/dev/null && echo sudo))$(SUDO)
PKG_INSTALL ?= $(eval PKG_INSTALL := $(or \
	$(shell command -v brew >/dev/null && echo 'brew install'), \
	$(shell command -v apt-get >/dev/null && echo '$(SUDO) apt-get update && $(SUDO) apt-get install -y'), \
	$(shell command -v dnf >/dev/null && echo '$(SUDO) dnf install -y'), \
	echo "no supported package manager" >&2;false))$(PKG_INSTALL)

export GIT_COMMIT ?= $(eval GIT_COMMIT := $(shell $(GIT) -C $(ROOTDIR) describe --tags --always --dirty 2>/dev/null))$(GIT_COMMIT)

export WEB_PORT ?= 3000
# The e2e suite starts its own preview server. Keeping it off WEB_PORT means a
# running `make dev` can't be mistaken for the build under test.
export E2E_PORT ?= 3220

.PHONY: FORCE
FORCE:

.PHONY: sudo
sudo:
	@$(SUDO) true

$(ROOTDIR)/.env: $(ROOTDIR)/.env.example
	@[ -f $@ ] && cp $@ $@.bak; cp $< $@
$(MAKEDIR)/env.mk: $(ROOTDIR)/.env
	@mkdir -p $(@D)
	@awk '/^[[:space:]]*(#|$$)/&&!m{next}'\
	'm{if(/"$$/){sub(/"$$/,"");print;print"endef";print"export "k;m=0}else print;next}'\
	'/^[A-Za-z_][A-Za-z0-9_]*=/{k=substr($$0,1,index($$0,"=")-1);v=substr($$0,index($$0,"=")+1);'\
	'if(v~/^"/&&v!~/"$$/){printf"define %s ?=\n",k;sub(/^"/,"",v);print v;m=1}else{gsub(/^"|"$$/,"",v);'\
	'if(v)printf"define %s ?=\n%s\nendef\nexport %s\n",k,v,k;else printf"%s ?=\nexport %s\n",k,k}}' $< > $@
