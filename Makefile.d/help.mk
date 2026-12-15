.PHONY: help

help: ## Show available make targets
	@printf "ThreeSwift make targets\n\n"
	@awk 'BEGIN {FS = ":.*## "} /^[A-Za-z0-9_.-]+:.*## / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@printf "\nVariables:\n"
	@printf "  FILTER=<pattern>                    Filter for test-filter and snapshot-record\n"
	@printf "  VERSION=X.Y.Z                       Version for docs-version and release targets\n"
	@printf "  IOS_SIM_TEST_DESTINATION=<dest>     Destination for ios-test\n"
	@printf "  SWIFT=<tool> XCODEBUILD=<tool> NPM=<tool>\n"
