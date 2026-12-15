.PHONY: build build-release resolve clean

build: ## Build the package for debugging with warnings as errors
	@cd "$(ROOT)" && $(SWIFT) build $(SWIFT_FLAGS)

build-release: ## Build the package for release with warnings as errors
	@cd "$(ROOT)" && $(SWIFT) build --configuration release $(RELEASE_SWIFT_FLAGS)

resolve: ## Resolve Swift package dependencies
	@cd "$(ROOT)" && $(SWIFT) package resolve

clean: ## Remove Swift build artifacts
	@cd "$(ROOT)" && $(SWIFT) package clean
