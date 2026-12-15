.PHONY: test test-filter snapshot-verify snapshot-record

test: ## Run the macOS test suite with Metal required for snapshots
	@cd "$(ROOT)" && set -o pipefail; THREE_SWIFT_REQUIRE_METAL=1 $(SWIFT) test $(XCBEAUTIFY_PIPE)

test-filter: ## Run tests matching FILTER=<pattern>
	@if [ -z "$(FILTER)" ]; then echo "Usage: make test-filter FILTER=<pattern>" >&2; exit 2; fi
	@cd "$(ROOT)" && set -o pipefail; $(SWIFT) test --filter "$(FILTER)" $(XCBEAUTIFY_PIPE)

snapshot-verify: ## Verify all golden snapshots without recording
	@cd "$(ROOT)" && set -o pipefail; $(SWIFT) test --filter "Snapshot" $(XCBEAUTIFY_PIPE)
	@cd "$(ROOT)" && set -o pipefail; $(SWIFT) test --filter "NodeMaterialRenderTests/snapshot" $(XCBEAUTIFY_PIPE)

snapshot-record: ## Record snapshots for FILTER=<pattern> locally (inspect changed PNGs)
	@if [ -z "$(FILTER)" ]; then echo "Usage: make snapshot-record FILTER=<pattern>" >&2; exit 2; fi
	@cd "$(ROOT)" && set -o pipefail; THREE_SWIFT_SNAPSHOT_RECORD=1 $(SWIFT) test --filter "$(FILTER)" $(XCBEAUTIFY_PIPE)
