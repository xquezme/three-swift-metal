SWIFT ?= swift
XCODEBUILD ?= xcodebuild
NPM ?= npm
SWIFT_FORMAT ?= $(shell command -v swift-format >/dev/null 2>&1 && echo swift-format || echo "xcrun swift-format")
XCBEAUTIFY ?= xcbeautify
XCBEAUTIFY_PIPE := 2>&1 | $(shell command -v "$(XCBEAUTIFY)" >/dev/null 2>&1 && echo "$(XCBEAUTIFY)" || echo cat)

SCHEME ?= ThreeSwift-Package
SWIFT_FLAGS ?= -Xswiftc -warnings-as-errors
RELEASE_SWIFT_FLAGS ?= -Xswiftc -warnings-as-errors -Xswiftc -Ounchecked -Xswiftc -cross-module-optimization
CODE_SIGNING ?= CODE_SIGNING_ALLOWED=NO

IOS_DEVICE_DESTINATION ?= generic/platform=iOS
IOS_SIM_DESTINATION ?= generic/platform=iOS Simulator
IOS_SIM_TEST_DESTINATION ?= platform=iOS Simulator,name=iPhone 17

.DELETE_ON_ERROR:
