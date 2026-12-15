.PHONY: ios-build ios-sim-build ios-build-for-testing ios-test apple-platforms tvos-build visionos-build

ios-build: ## Build the package for iOS devices without code signing
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination '$(IOS_DEVICE_DESTINATION)' $(CODE_SIGNING) build $(XCBEAUTIFY_PIPE)

ios-sim-build: ## Build the package for the iOS Simulator without code signing
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination '$(IOS_SIM_DESTINATION)' $(CODE_SIGNING) build $(XCBEAUTIFY_PIPE)

ios-build-for-testing: ## Build the iOS Simulator test bundles without code signing
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination '$(IOS_SIM_DESTINATION)' $(CODE_SIGNING) build-for-testing $(XCBEAUTIFY_PIPE)

ios-test: ## Run the iOS Simulator test suite on IOS_SIM_TEST_DESTINATION
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination '$(IOS_SIM_TEST_DESTINATION)' $(CODE_SIGNING) test $(XCBEAUTIFY_PIPE)

apple-platforms: ios-build ios-sim-build ios-build-for-testing ## Build all iOS device and Simulator gates

tvos-build: ## Build the package for tvOS without code signing
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination 'generic/platform=tvOS' $(CODE_SIGNING) build $(XCBEAUTIFY_PIPE)

visionos-build: ## Build the package for visionOS without code signing
	@cd "$(ROOT)" && set -o pipefail; $(XCODEBUILD) -scheme $(SCHEME) -destination 'generic/platform=visionOS' $(CODE_SIGNING) build $(XCBEAUTIFY_PIPE)
