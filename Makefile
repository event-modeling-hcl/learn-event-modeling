SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := help

PORT ?= 8080
EMHCL ?= emhcl
DART ?= dart
JASPR ?= jaspr

MODEL_FILES := spec/eve_workshop.em.hcl spec/bike_repair_shop.em.hcl spec/bike_repair_shop_v2.em.hcl spec/bike_repair_shop_v3.em.hcl
MODEL_DIR := docs/event-modeling
PAGES_DIR := build/pages
VERSION := $(shell sed -n 's/^version: *//p' pubspec.yaml)
TAG := v$(VERSION)
JASPR_DEFINES := --dart-define=APP_VERSION=$(TAG)

.PHONY: help deps model-validate model-fmt-check model-fmt fmt-check fmt analyze fix test test-slice gate build pages ci serve preview clean version release-check release-notes prepare-release

help: ## Show available helper targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Resolve Dart package dependencies
	$(DART) pub get

model-validate: ## Validate all Event Modeling HCL models
	$(EMHCL) validate spec/eve_workshop.em.hcl
	$(EMHCL) validate spec/bike_repair_shop.em.hcl
	$(EMHCL) validate spec/bike_repair_shop_v2.em.hcl
	$(EMHCL) validate spec/bike_repair_shop_v3.em.hcl
	$(EMHCL) validate $(MODEL_DIR)

model-fmt-check: ## Check formatting of all Event Modeling HCL models
	$(EMHCL) fmt --check spec/eve_workshop.em.hcl
	$(EMHCL) fmt --check spec/bike_repair_shop.em.hcl
	$(EMHCL) fmt --check spec/bike_repair_shop_v2.em.hcl
	$(EMHCL) fmt --check spec/bike_repair_shop_v3.em.hcl
	$(EMHCL) fmt --check $(MODEL_DIR)

model-fmt: ## Format all Event Modeling HCL models in place
	$(EMHCL) fmt -w spec/eve_workshop.em.hcl
	$(EMHCL) fmt -w spec/bike_repair_shop.em.hcl
	$(EMHCL) fmt -w spec/bike_repair_shop_v2.em.hcl
	$(EMHCL) fmt -w spec/bike_repair_shop_v3.em.hcl
	$(EMHCL) fmt -w $(MODEL_DIR)

fmt-check: ## Check Dart code formatting without modifying files
	$(DART) format --output=none --set-exit-if-changed .

fmt: ## Format Dart source files in place
	$(DART) format .

analyze: ## Run Dart static analysis treating infos as failures
	$(DART) analyze --fatal-infos

fix: ## Apply automated Dart lint fixes
	$(DART) fix --apply

test: ## Run the full Dart test suite
	$(DART) test

test-slice: ## Run tests for one slice (usage: make test-slice SLICE=start_workshop)
	@test -n "$(SLICE)" || { echo "Pass SLICE=<slice_name>" >&2; exit 1; }
	$(DART) test test/slices/$(SLICE)/

gate: model-validate model-fmt-check fmt-check analyze test ## Run the full pre-commit quality gate

build: ## Build the Jaspr client web app into build/jaspr, stamped with the release tag
	$(JASPR) build $(JASPR_DEFINES)

pages: build ## Stage clean static HTML/JS/CSS/font assets for GitHub Pages into build/pages
	rm -rf $(PAGES_DIR)
	mkdir -p $(PAGES_DIR)
	cp build/jaspr/index.html build/jaspr/main.client.dart.js build/jaspr/styles.css build/jaspr/favicon.ico $(PAGES_DIR)/
	cp -r build/jaspr/fonts $(PAGES_DIR)/fonts
	touch $(PAGES_DIR)/.nojekyll
	test -f $(PAGES_DIR)/index.html
	test -f $(PAGES_DIR)/main.client.dart.js

ci: gate pages ## Run the full quality gate and stage the GitHub Pages build

serve: ## Start the Jaspr dev server on PORT (default 8080)
	$(JASPR) serve --port $(PORT) $(JASPR_DEFINES)

preview: pages ## Serve the staged GitHub Pages bundle locally on PORT (default 8080)
	python3 -m http.server $(PORT) --directory $(PAGES_DIR)

version: ## Print the release tag (vX.Y.Z) from the version in pubspec.yaml
	@echo $(TAG)

release-check: ## Check pubspec.yaml version, CHANGELOG.md section, and tag agree (usage: make release-check REF=v0.1.0)
	@[[ "$(VERSION)" =~ ^[0-9]+\.[0-9]+\.[0-9]+$$ ]] || { echo "pubspec.yaml version '$(VERSION)' is not X.Y.Z" >&2; exit 1; }
	@test -z "$(REF)" || test "$(REF)" = "$(TAG)" || { echo "Tag $(REF) does not match pubspec.yaml version $(TAG)" >&2; exit 1; }
	@grep -Eq '^## \[$(subst .,\.,$(VERSION))\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$$' CHANGELOG.md || { echo "CHANGELOG.md has no '## [$(VERSION)] - YYYY-MM-DD' section" >&2; exit 1; }
	@echo "Release $(TAG) is consistent."

release-notes: ## Print the CHANGELOG.md section of the pubspec.yaml version
	@awk -v head='## [$(VERSION)]' 'index($$0, head) == 1 { on = 1; next } on && (/^## \[/ || /^\[[^]]+\]: /) { exit } on' CHANGELOG.md

prepare-release: ## Set pubspec.yaml version and move [Unreleased] into a dated CHANGELOG.md section (usage: make prepare-release version=v0.2.0)
	@new="$(version)"; new="$${new#v}"; old="$(VERSION)"; \
	[[ "$$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$$ ]] || { echo "Usage: make prepare-release version=vX.Y.Z" >&2; exit 1; }; \
	[[ "$$new" != "$$old" && "$$(printf '%s\n' "$$old" "$$new" | sort -V | tail -n1)" == "$$new" ]] || { echo "v$$new is not newer than pubspec.yaml version v$$old" >&2; exit 1; }; \
	! git rev-parse -q --verify "refs/tags/v$$new" >/dev/null || { echo "Tag v$$new already exists" >&2; exit 1; }; \
	awk '/^## \[Unreleased\]$$/ { on = 1; next } on && /^## \[/ { exit } on && NF { found = 1 } END { exit !found }' CHANGELOG.md || { echo "CHANGELOG.md [Unreleased] section is empty" >&2; exit 1; }; \
	awk -v new="$$new" -v old="$$old" -v date="$$(date +%F)" ' \
	  $$0 == "## [Unreleased]" { print; print ""; print "## [" new "] - " date; next } \
	  /^\[Unreleased\]: / { repo = $$0; sub(/^\[Unreleased\]: /, "", repo); sub(/\/compare\/.*$$/, "", repo); \
	    print "[Unreleased]: " repo "/compare/v" new "...HEAD"; print "[" new "]: " repo "/compare/v" old "...v" new; next } \
	  { print }' CHANGELOG.md > CHANGELOG.md.tmp && mv CHANGELOG.md.tmp CHANGELOG.md; \
	sed -i "s/^version: .*/version: $$new/" pubspec.yaml; \
	$(MAKE) --no-print-directory release-check REF="v$$new"; \
	echo "Next: review the diff, run 'make gate', commit 'chore: Release v$$new', push, then tag v$$new."

clean: ## Remove build artifacts
	rm -rf build
