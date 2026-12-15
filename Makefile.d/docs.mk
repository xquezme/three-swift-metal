.PHONY: docs-install docs-build docs-api docs-api-check docs-version docs-dev docs-serve docs-clean

docs-install: ## Install the Docusaurus docs toolchain with npm ci
	@cd "$(ROOT)" && $(NPM) --prefix docs ci

docs-build: docs-install ## Build the static Docusaurus site into docs/build
	@cd "$(ROOT)" && $(NPM) --prefix docs run build

docs-api: ## Regenerate the API reference pages
	@cd "$(ROOT)" && $(NPM) --prefix docs run docs:api

docs-api-check: ## Verify generated API reference pages are current
	@cd "$(ROOT)" && $(NPM) --prefix docs run docs:api:check

docs-version: ## Snapshot versioned docs with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make docs-version VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && $(NPM) --prefix docs run docs:version "$(VERSION)"

docs-dev: ## Start the Docusaurus development server
	@cd "$(ROOT)" && $(NPM) --prefix docs start

docs-serve: ## Serve the built Docusaurus site from docs/build
	@cd "$(ROOT)" && $(NPM) --prefix docs run serve

docs-clean: ## Clear Docusaurus caches
	@cd "$(ROOT)" && $(NPM) --prefix docs run clear
