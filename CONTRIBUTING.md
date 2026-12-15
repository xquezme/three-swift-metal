# Contributing to ThreeSwift

ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API. It uses Metal as the only renderer. This file describes setup and submission steps.

## Setup

```bash
git clone https://github.com/xquezme/three-swift.git
cd three-swift
make setup
make build
make test
make check
make help
```

Requirements: macOS 15+, iOS 18+, Swift 6.2+, Xcode 26+, and a Metal-capable Mac for rendering tests. Simulator tests need an iOS Simulator runtime. Package products use no other toolchain. The docs site under `docs/` needs Node 22+ and npm.

`make setup` installs the Homebrew tools from `Brewfile` (`gh`, `node`, `swift-format`, and `xcbeautify`) and runs `npm ci` for the docs site. Install Homebrew first if it is missing.

Change shared code with these checks:

```bash
make apple-platforms
make ios-test IOS_SIM_TEST_DESTINATION='platform=iOS Simulator,name=iPhone 17'
```

`make apple-platforms` runs the iOS device build, the iOS Simulator build, and the Simulator `build-for-testing` gate. `make ios-test` runs the simulator suite. Override `IOS_SIM_TEST_DESTINATION` to use another destination. `make format` formats Swift files with swift-format. `make format-check` verifies formatting. `make lint` runs static checks. `make check` runs `Scripts/check.sh`. Make targets live under `Makefile.d/`: `build.mk`, `test.mk`, `quality.mk`, `platform.mk`, `docs.mk`, `release.mk`, `examples.mk`, `common.mk`, and `help.mk`.

`Package.swift` declares tvOS 18+ and visionOS 2+. Check them with `make tvos-build` and `make visionos-build`. Keep platform guards compatible with both targets.

## Change rules

- Migrate one Three.js class or one small related add-on slice per pull request.
- Follow the migration loop: write a failing Swift Testing test, migrate the API and behavior from the Three.js source, pass the test, add docs, run `make check`, commit.
- Match Three.js names, defaults, property mutability, and method base names. Do not add behavior.
- If an implementation needs an Apple-native replacement, record the reason and the replacement in internal notes outside the public tree. Describe the change in the pull request.
- Update `skills/three-swift/references/api-mapping.md` in the same pull request as the API change.
- Update `CHANGELOG.md` with the added, changed, fixed, or removed behavior. Use final user-facing terms. Do not mention prompts, requests, plans, stages, or unfinished work. Keep one concise bullet per change. Edit existing bullets in place.
- Use plain technical English in the style of ASD-STE100. Use short sentences, active voice, and present tense. Start instructions with an imperative verb. Remove filler, vague claims, and speculation.


## Three.js revision and third-party notices

- Record the exact Three.js commit hash in `THIRD_PARTY_NOTICES.md`. Use the full 40-character hash.
- Update the revision and `CHANGELOG.md` in the same pull request when the Three.js reference changes.
- Keep each fixture directory `SOURCE.md` file current. Name the original Three.js path and license.
- Add license and attribution entries when you migrate a codec or copy third-party material.
- Run `make third-party-check` before you submit third-party or revision changes.

## Commits and pull requests

- Use Conventional Commits in the imperative mood: `feat(math): migrate Vector3`, `fix(renderer): restore depth clear`, `docs(math): add Vector3 examples`.
- Keep each commit buildable and tested.
- Keep history linear. Rebase on `main`. Do not merge. Pull requests squash into one commit. Complete the pull request template checklist.
- Use Foundation, CoreGraphics, CoreVideo, ImageIO, and Metal APIs first. Put platform-only code behind `#if os(iOS)` or `#if os(macOS)` in the file that needs it. Provide the same behavior on both platforms. Do not put AppKit-only types in public API.
- Run `swift build -Xswiftc -warnings-as-errors`, `swift test`, `Scripts/check.sh`, the iOS device build, and the iOS Simulator build before you submit shared code changes. Run the simulator test suite when a runtime exists.
- Do not mention tools, assistants, or automation in commits, pull requests, issues, or release notes. Write as the maintainer. Do not add emoji. Do not add tool co-author trailers.
- Do not commit temporary files, helper scripts, generated manifests, or local research checkouts. The public tree contains only code, tests, docs, and standard project files.

## Tests

- Use Swift Testing (`import Testing`) only. Migrate the Three.js test cases first. Add Swift-specific tests after them.
- Snapshot tests use `ThreeSnapshotTesting`. Update images with `make snapshot-record FILTER=<Suite>`. Check them with `make snapshot-verify`.

## Docs

- Add a doc comment to each public symbol. When the Three.js docs page has an example, add a `js` fence followed by a `swift` fence. You may put a `typescript` fence between them.
- The Docusaurus site lives under `docs/`. The landing page and guides are in `docs/docs/index.md` and `docs/docs/guides/`. Module pages are in `docs/docs/modules/`. Versioned snapshots are in `docs/versioned_docs/`. See [docs/README.md](docs/README.md).
- `docs/docs/api/` contains generated pages. Regenerate with `npm --prefix docs run docs:api` after public API changes. Do not edit generated API pages by hand.
- Run `swift Scripts/check-docs.swift`, `npm --prefix docs run docs:api:check`, and `npm --prefix docs run build` when docs change.
- Each example is an adjacent `js` fence and `swift` fence. An optional `typescript` fence goes between them. The tab script shows one Three.js, TypeScript, or Three.swift switch. Do not pair `bash` or `text` fences.

### Versioned docs

- Released snapshots do not change. Do not edit files in `docs/versioned_docs/version-*` or `docs/versioned_sidebars/` for a past release.
- For a release, update `docs/docs/`, run `npm --prefix docs run docs:api`, and create the snapshot with `npm --prefix docs run docs:version X.Y.Z`.
- Update `docs.lastVersion` and the `versions` map in `docs/docusaurus.config.ts`. Rebuild. Commit `docs/docs/`, `docs/versioned_docs/version-X.Y.Z/`, `docs/versioned_sidebars/version-X.Y.Z-sidebars.json`, and `docs/versions.json` together.

## Releases

Only `@xquezme` may publish a release. `Scripts/release.sh` and `.github/workflows/release.yml` enforce this account.

- Use SemVer `0.x.y` and an annotated tag `v0.x.y`. Release notes come from `CHANGELOG.md`.
- Run `make release-prepare VERSION=X.Y.Z`. It updates `CHANGELOG.md`, regenerates API docs, snapshots docs, and updates `docs/docusaurus.config.ts`. Review and commit the changes.
- Run `make release-verify VERSION=X.Y.Z`. Create the tag with `make release-tag VERSION=X.Y.Z`.
- Run `make release-publish VERSION=X.Y.Z`. It pushes `main` and the tag. The release workflow runs checks and creates the GitHub Release from `CHANGELOG.md`.
- `.github/workflows/docs.yml` deploys docs to GitHub Pages from `main`. Keep the repository Pages source set to GitHub Actions.