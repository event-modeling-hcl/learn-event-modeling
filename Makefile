SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := help

PORT ?= 8080
EMHCL ?= emhcl
DART ?= dart
JASPR ?= jaspr

MODEL_FILES := spec/eve_workshop.em.hcl spec/bike_repair_shop.em.hcl
MODEL_DIR := docs/event-modeling
PAGES_DIR := build/pages

.PHONY: help deps model-validate model-fmt-check model-fmt fmt-check fmt analyze fix test test-slice gate build pages ci serve preview clean

help: ## Show available helper targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Resolve Dart package dependencies
	$(DART) pub get

model-validate: ## Validate all Event Modeling HCL models
	$(EMHCL) validate spec/eve_workshop.em.hcl
	$(EMHCL) validate spec/bike_repair_shop.em.hcl
	$(EMHCL) validate $(MODEL_DIR)

model-fmt-check: ## Check formatting of all Event Modeling HCL models
	$(EMHCL) fmt --check spec/eve_workshop.em.hcl
	$(EMHCL) fmt --check spec/bike_repair_shop.em.hcl
	$(EMHCL) fmt --check $(MODEL_DIR)

model-fmt: ## Format all Event Modeling HCL models in place
	$(EMHCL) fmt -w spec/eve_workshop.em.hcl
	$(EMHCL) fmt -w spec/bike_repair_shop.em.hcl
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

build: ## Build the Jaspr client web app into build/jaspr
	$(JASPR) build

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
	$(JASPR) serve --port $(PORT)

preview: pages ## Serve the staged GitHub Pages bundle locally on PORT (default 8080)
	python3 -m http.server $(PORT) --directory $(PAGES_DIR)

clean: ## Remove build artifacts
	rm -rf build
