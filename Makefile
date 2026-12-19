# Standalone Blacksmith Shelves Catalog (frumplethrall/Blacksmith.shelves)
# Packages declarative Shelf recipes (shelf_mono, shelf_steam) for GitHub Releases
# and local installation into ~/Library/Application Support/Blacksmith/Shelves/.

BLACKSMITH_SDK     ?= $(HOME)/Library/Application Support/Blacksmith/SDK
SHELVES_INSTALL_DIR ?= $(HOME)/Library/Application Support/Blacksmith/Shelves
RELEASE_DIR        ?= $(abspath $(CURDIR)/..)/Release Build
SOURCE_AUDIT       ?= $(shell for p in "$(BLACKSMITH_SDK)/bin/bs-source-audit" "../Blacksmith/scripts/audit_masterlist.py"; do [ -f "$$p" ] && { printf '%s' "$$p"; break; }; done)

CATALOG_VERSION := 1.0.0.0
SHELVES         := shelf_mono shelf_steam
BUILD           := build
REL             := $(BUILD)/release

.PHONY: all audit install release clean

all: $(patsubst %,$(REL)/%.zip,$(SHELVES))

$(REL):
	@mkdir -p $@

$(REL)/%.zip: %/shelf.conf | $(REL)
	@rm -f $@
	@/usr/bin/ditto -c -k --keepParent "$*" "$@"
	@echo "[OK] Packaged $* -> $@"

audit: all
	@for s in $(SHELVES); do \
	  test -f "$$s/shelf.conf" || { echo "[FAIL] missing $$s/shelf.conf"; exit 1; }; \
	  grep -qx "id = $$s" "$$s/shelf.conf" || { echo "[FAIL] $$s/shelf.conf id mismatch"; exit 1; }; \
	  grep -q '^version = ' "$$s/shelf.conf" || { echo "[FAIL] $$s/shelf.conf missing version"; exit 1; }; \
	  grep -q '^kind = ' "$$s/shelf.conf" || { echo "[FAIL] $$s/shelf.conf missing kind"; exit 1; }; \
	  test -f "$(REL)/$$s.zip" || { echo "[FAIL] missing $(REL)/$$s.zip"; exit 1; }; \
	done
	@if grep -rn '/Users/' shelf_*/ blacksmith-source.json README.md; then \
	  echo "[FAIL] hardcoded /Users/ path leaked"; exit 1; \
	fi
	@test -n "$(SOURCE_AUDIT)" || { echo "[FAIL] bs-source-audit not found (install Blacksmith SDK or set SOURCE_AUDIT=...)"; exit 1; }
	@python3 "$(SOURCE_AUDIT)" --check-source blacksmith-source.json
	@echo "[PASS] Blacksmith.shelves audit clean (2/2 shelves + blacksmith-source.json verified)"

install: audit
	@mkdir -p "$(DESTDIR)$(SHELVES_INSTALL_DIR)"
	@for s in $(SHELVES); do \
	  rm -rf "$(DESTDIR)$(SHELVES_INSTALL_DIR)/$$s"; \
	  cp -R "$$s" "$(DESTDIR)$(SHELVES_INSTALL_DIR)/"; \
	done
	@echo "[OK] Installed $(SHELVES) -> $(DESTDIR)$(SHELVES_INSTALL_DIR)/"

release: audit
	@mkdir -p "$(RELEASE_DIR)/Shelves"
	@rm -f "$(REL)/blacksmith-source.json"
	@python3 "$(SOURCE_AUDIT)" --stamp-release \
	  --source blacksmith-source.json \
	  --out "$(REL)/blacksmith-source.json" \
	  --tag "v$(CATALOG_VERSION)" \
	  --version "$(CATALOG_VERSION)" \
	  --asset "shelf_mono=$(REL)/shelf_mono.zip" \
	  --asset "shelf_steam=$(REL)/shelf_steam.zip"
	@for s in $(SHELVES); do \
	  rm -rf "$(RELEASE_DIR)/Shelves/$$s"; \
	  cp -R "$$s" "$(RELEASE_DIR)/Shelves/"; \
	done
	@cp -f "$(REL)/shelf_mono.zip" "$(REL)/shelf_steam.zip" "$(REL)/blacksmith-source.json" "$(RELEASE_DIR)/Shelves/"
	@echo "[OK] Staged Blacksmith Shelves release -> $(REL)/ & $(RELEASE_DIR)/Shelves/"

clean:
	rm -rf $(BUILD)
