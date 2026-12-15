.PHONY: setup

setup: ## Install Homebrew tools and docs dependencies
	@if ! command -v brew >/dev/null 2>&1; then echo "Homebrew is required. Install it from https://brew.sh." >&2; exit 1; fi
	@cd "$(ROOT)" && HOMEBREW_NO_AUTO_UPDATE=1 brew bundle --file Brewfile
	@cd "$(ROOT)" && $(NPM) --prefix docs ci
