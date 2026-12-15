#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

ALLOWED_OWNER="${THREESWIFT_RELEASE_OWNER:-xquezme}"
REPOSITORY="xquezme/three-swift"

usage() {
    cat <<'EOF'
Usage: Scripts/release.sh <command> <version>

Commands:
  prepare <version>   Update CHANGELOG, API docs, versioned docs, and site config
  verify  <version>   Run lint, tests, iOS builds, API check, and docs build
  notes   <version>   Print release notes extracted from CHANGELOG.md
  tag     <version>   Create annotated tag v<version> on the current clean main commit
  publish <version>   Push main and the release tag as the maintainer (triggers GitHub Release)

Only @xquezme may publish releases. Publishing requires authenticated GitHub account xquezme.
EOF
}

fail() {
    echo "release: $*" >&2
    exit 1
}

require_version() {
    local version="${1:-}"
    if [ -z "$version" ]; then
        fail "version is required (X.Y.Z)"
    fi
    if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]]; then
        fail "version must be SemVer without a leading v: X.Y.Z"
    fi
}

require_clean() {
    if [ -n "$(git status --porcelain)" ]; then
        fail "working tree is not clean; commit or stash changes first"
    fi
}

require_main() {
    local branch
    branch="$(git branch --show-current)"
    if [ "$branch" != "main" ]; then
        fail "releases must be prepared from main (current branch: ${branch:-detached})"
    fi
}

require_owner() {
    if ! command -v gh >/dev/null 2>&1; then
        fail "GitHub CLI (gh) is required to publish a release"
    fi
    local login
    login="$(gh api user --jq .login 2>/dev/null || true)"
    if [ "$login" != "$ALLOWED_OWNER" ]; then
        fail "publishing is restricted to @${ALLOWED_OWNER} (authenticated as ${login:-unknown})"
    fi
    local repo
    repo="$(gh repo view "$REPOSITORY" --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)"
    if [ "$repo" != "$REPOSITORY" ]; then
        fail "publishing is restricted to ${REPOSITORY}"
    fi
}

require_notes() {
    swift Scripts/release-notes.swift "$1" >/dev/null
}

command="${1:-}"
version="${2:-}"

case "$command" in
    prepare)
        require_version "$version"
        require_clean
        require_main
        if git rev-parse -q --verify "refs/tags/v${version}" >/dev/null; then
            fail "tag v${version} already exists"
        fi
        swift Scripts/prepare-release.swift "$version"
        if [ ! -d "docs/node_modules" ]; then
            npm --prefix docs ci
        fi
        npm --prefix docs run docs:api
        if [ ! -d "docs/versioned_docs/version-${version}" ]; then
            npm --prefix docs run docs:version "$version"
        else
            echo "release: versioned docs for ${version} already exist; keeping the snapshot unchanged"
        fi
        echo "release: reviewed changes prepared for ${version}."
        echo "release: commit the release changes, then run: Scripts/release.sh verify ${version}"
        ;;
    verify)
        require_version "$version"
        require_clean
        require_notes "$version"
        make check
        make apple-platforms
        make docs-api-check
        make docs-build
        echo "release: verification passed for ${version}."
        ;;
    notes)
        require_version "$version"
        swift Scripts/release-notes.swift "$version"
        ;;
    tag)
        require_version "$version"
        require_clean
        require_main
        require_notes "$version"
        if git rev-parse -q --verify "refs/tags/v${version}" >/dev/null; then
            fail "tag v${version} already exists"
        fi
        git tag -a "v${version}" -m "Release ${version}"
        echo "release: created tag v${version}."
        ;;
    publish)
        require_version "$version"
        require_owner
        require_clean
        require_main
        require_notes "$version"
        if ! git rev-parse -q --verify "refs/tags/v${version}" >/dev/null; then
            fail "tag v${version} does not exist; run Scripts/release.sh tag ${version} first"
        fi
        if [ "$(git rev-parse "v${version}^{commit}")" != "$(git rev-parse HEAD)" ]; then
            fail "tag v${version} does not point at HEAD"
        fi
        if [ -z "$(git remote get-url origin 2>/dev/null || true)" ]; then
            fail "git remote origin is not configured"
        fi
        git push origin main
        git push origin "refs/tags/v${version}"
        echo "release: pushed v${version}; GitHub Actions will publish the release."
        ;;
    *)
        usage
        exit 2
        ;;
esac
