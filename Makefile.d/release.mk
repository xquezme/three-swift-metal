.PHONY: release-prepare release-verify release-notes release-tag release-publish

release-prepare: ## Prepare changelog, API docs, and versioned docs with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make release-prepare VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && Scripts/release.sh prepare "$(VERSION)"

release-verify: ## Run release verification with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make release-verify VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && Scripts/release.sh verify "$(VERSION)"

release-notes: ## Print release notes from CHANGELOG.md with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make release-notes VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && Scripts/release.sh notes "$(VERSION)"

release-tag: ## Create annotated release tag vX.Y.Z with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make release-tag VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && Scripts/release.sh tag "$(VERSION)"

release-publish: ## Push main and release tag as maintainer with VERSION=X.Y.Z
	@if [ -z "$(VERSION)" ]; then echo "Usage: make release-publish VERSION=X.Y.Z" >&2; exit 2; fi
	@cd "$(ROOT)" && Scripts/release.sh publish "$(VERSION)"
