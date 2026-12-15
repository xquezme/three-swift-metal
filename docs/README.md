# ThreeSwift Documentation Site

The site at <https://xquezme.github.io/three-swift/> is a static Docusaurus site on GitHub Pages. It uses no hosted search service and no external runtime API. iOS and macOS are supported targets. tvOS and visionOS also build by default. Node and Docusaurus are development tools in this directory. No docs dependency enters Swift package products.

## Structure

The site root is `docs/`. Docusaurus content is under `docs/docs/`. The repository skill is under `skills/three-swift/`.

- `docs/docs/`: current documentation, served as Next at `/docs/next/`.
  - `docs/docs/index.md`: overview.
  - `docs/docs/guides/`: Getting Started, Migration Guide, and Architecture.
  - `docs/docs/modules/`: module pages.
  - `docs/docs/api/<Module>/<Type>.md`: generated API pages. Do not edit them by hand.
- `docs/versioned_docs/version-0.1.0/`: snapshot of the baseline release, served at `/docs/`.
- `docs/versioned_sidebars/` and `docs/versions.json`: version sidebars and the version list.
- `docs/sidebars.ts` and `docs/api-sidebar.json`: docs sidebar. API generation refreshes the API part.
- `docs/docusaurus.config.ts`: site metadata, JSON-LD, navbar, footer, versions, and paired-tab assets.
- `docs/src/css/custom.css`, `docs/src/pages/index.tsx`, and `docs/src/pages/index.module.css`: theme and landing page.
- `docs/static/img/`: logo and favicon. `docs/static/js/paired-tabs.js` and `docs/static/css/paired-tabs.css`: language switch.
- `docs/static/robots.txt`: crawler policy with the sitemap URL.
- `docs/scripts/generate-api-docs.mjs`: API reference generator with Node standard library only.
- `docs/scripts/postbuild.mjs`: writes `llms.txt`, `llms-full.txt`, and Markdown mirrors. It checks robots and sitemap output.

## Local development

Requirements: Node 22+ and npm.

```bash
make docs-install
make docs-api
make docs-api-check
make docs-build
make docs-dev
make docs-serve
make docs-version VERSION=X.Y.Z
```

Run `npm --prefix docs run build` to regenerate API pages, build the Docusaurus site, check broken links and anchors, and run `docs/scripts/postbuild.mjs`. From the repository root, `Scripts/build-docs.sh` runs `npm ci` and the full build for CI parity.

## API reference generation

`docs/scripts/generate-api-docs.mjs` finds public `class`, `struct`, `enum`, `actor`, `protocol`, and `typealias` declarations in `Sources/**/*.swift`. It includes public members, initializers, enum cases, nested types, extension members, `///` doc comments, and paired examples. It writes `docs/docs/api/<Module>/<Type>.md`, one index per module, `docs/docs/api/index.md`, and `api-sidebar.json`.

```bash
npm --prefix docs run docs:api
npm --prefix docs run docs:api:check
```

Regenerate after you change public Swift declarations or doc comments. Commit the generated files. `.github/workflows/docs.yml` runs `docs:api:check` before the build. Generated declaration blocks use a titled `swift` fence, `swift title="Declaration"`. `Scripts/check-docs.swift` pairs only real `js` and `swift` examples. The generator escapes MDX-sensitive characters outside code fences.

## Authoring rules

- Each code example is an adjacent `js` fence and `swift` fence. You may put a `typescript` fence between them. `docs/static/js/paired-tabs.js` adds one Three.swift, Three.js, or Three.ts switch to each group, with Three.swift active by default. When a `typescript` fence is absent, the script creates the Three.ts tab from the Three.js example and adds exact `THREE.*` constructor types. It saves the choice in `localStorage` and syncs all pairs on the page. All blocks stay in static HTML. Do not pair `bash` or `text` fences. The script waits for hydration and removes duplicate toolbars.
- Public symbols keep doc comments with paired examples when Three.js has an example.
- Run `swift Scripts/check-docs.swift` after Markdown or doc comment changes. It scans Swift doc comments, `docs/docs/`, and `docs/versioned_docs/`.
- `llms.txt`, `llms-full.txt`, and `.md` mirrors are build output. Do not commit files under `build/`.

## Versioned docs

Released documentation does not change. The `0.1.0` snapshot is in `versioned_docs/version-0.1.0/` and serves at `/docs/`. Current docs serve as Next at `/docs/next/`.

For a new release:

1. Update `docs/docs/` and run `npm --prefix docs run docs:api`. Run `npm --prefix docs run build` and `swift Scripts/check-docs.swift`.
2. Run `make release-prepare VERSION=X.Y.Z`. It updates `CHANGELOG.md`, generates API pages, creates the docs snapshot, and updates `docs/docusaurus.config.ts`. The snapshot command is:

   ```bash
   npm --prefix docs run docs:version X.Y.Z
   ```

   It copies `docs/docs/` to `docs/versioned_docs/version-X.Y.Z/`, writes `docs/versioned_sidebars/version-X.Y.Z-sidebars.json`, and updates `docs/versions.json`.
3. Run `npm --prefix docs run build`. Check that `/docs/...` serves the release, `/docs/next/...` serves current docs, and the version menu lists both.
4. Commit `docs/docs/`, `docs/docs/api/`, `docs/versioned_docs/version-X.Y.Z/`, `docs/versioned_sidebars/version-X.Y.Z-sidebars.json`, and `docs/versions.json` together.

Do not edit files in a released `docs/versioned_docs/version-*` directory. Change `docs/docs/` and include the fix in the next snapshot. For a release-only correction, restore from the release tag.

## GitHub Pages deployment

`.github/workflows/docs.yml` deploys the site to GitHub Pages on each push to `main` and on manual dispatch. Set the Pages source to GitHub Actions. `docusaurus.config.ts` uses `baseUrl: '/three-swift/'`, so the site URL is `https://xquezme.github.io/three-swift/`. The workflow installs docs dependencies, checks API pages, builds to `docs/build`, uploads the Pages artifact, and deploys with `actions/deploy-pages`.

## Static output

- `sitemap.xml`: written by the classic preset sitemap plugin with `changefreq: weekly` and `priority: 0.5`.
- `robots.txt`: copied from `static/robots.txt`. It points to `https://xquezme.github.io/three-swift/sitemap.xml`.
- JSON-LD: `headTags` in `docusaurus.config.ts` emits `WebSite`, `SoftwareSourceCode`, and `Organization` data on each page. Docusaurus adds canonical and Open Graph tags.
- `build/llms.txt`: Markdown index of each guide, module, and API page for each docs version. It includes titles, URLs, Markdown mirror links, and descriptions.
- `build/llms-full.txt`: concatenated Markdown of each docs page, including the versioned snapshot.
- `build/**/*.md`: Markdown mirrors written beside each HTML route, such as `build/docs/guides/getting-started.md`.
- `build/js/paired-tabs.js` and `build/css/paired-tabs.css`: tab runtime and styles loaded from the base URL.
