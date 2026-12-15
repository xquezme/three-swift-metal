---
name: three-swift
description: Work on ThreeSwift: repo rules, builds, tests, docs, migrations.
---

# ThreeSwift

Use this skill for work in the ThreeSwift repository. ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API. Metal is the only renderer. This skill covers repository work, build and test commands, architecture, documentation, Objective-C facades, SwiftUI hosting, provenance, and Three.js conversion.

## Repository map

| Path | Purpose |
| --- | --- |
| `Sources/<Target>/` | SwiftPM library targets. Add types under the owning target. |
| `Tests/<Target>Tests/` | Swift Testing suites for each target. |
| `docs/` | Docusaurus site, guides, module pages, and generated API pages. |
| `Examples/Showcase/` | macOS showcase app and PNG render entry point. |
| `Examples/Gallery/` | SwiftUI example gallery with snapshot tests. |
| `Examples/ObjectiveC/` | macOS Objective-C example for the `ThreeObjC` product. |
| `Scripts/` | Static checks, API parity, docs helpers, release scripts. |
| `Makefile.d/` | Make targets grouped by build, test, quality, platform, docs, examples, release, and setup. |
| `Brewfile` | Homebrew tools used for local development. |
| `skills/three-swift/` | This repository skill and its references. |

Read `AGENTS.md` before a change. Keep the public Three.js API as the specification. Keep class names, defaults, mutability, and behavior.

## Core rules

- Use Swift and Apple system frameworks only. Add no runtime dependencies. `ThreeMacrosPlugin` is the only target with `swift-syntax`.
- Use one Metal backend. `WebGLRenderer` and `WebGPURenderer` are migration typealiases only.
- Make mutable reference objects `@MainActor`. Make math and payload value types `Sendable` structs.
- Use Float32 simd values, radians, a right-handed Y-up frame, and column-major `Matrix4`.
- Keep `ThreeDSL` optional. The class API must not depend on it.
- Add doc comments with paired `js` and `swift` examples when the Three.js page has an example.
- Use Swift Testing. Migrate the Three.js test first, then add Swift-specific tests.
- For Objective-C parity, add `TSW`-prefixed `@objc` facades in `ThreeObjC` for public API changes. Update `Examples/ObjectiveC` and the Objective-C docs in the same change.
- Record the exact Three.js commit hash in `THIRD_PARTY_NOTICES.md`. Update it with the revision and changelog when the reference changes.
- Write public text in plain technical English. Use short sentences, active voice, and present tense.

## Commands

| Task | Command |
| --- | --- |
| Setup environment | `make setup` |
| Build | `make build` |
| Release build | `make build-release` |
| Run tests | `make test` |
| Run one suite | `make test-filter FILTER=<pattern>` |
| Verify snapshots | `make snapshot-verify` |
| Record snapshots | `make snapshot-record FILTER=<pattern>` |
| Static checks | `make lint` |
| Full local gate | `make check` |
| Apple platform builds | `make apple-platforms` |
| iOS device build | `make ios-build` |
| iOS Simulator build | `make ios-sim-build` |
| iOS simulator tests | `make ios-test IOS_SIM_TEST_DESTINATION='platform=iOS Simulator,name=iPhone 17'` |
| tvOS build | `make tvos-build` |
| visionOS build | `make visionos-build` |
| Regenerate API docs | `npm --prefix docs run docs:api` |
| Check generated API docs | `npm --prefix docs run docs:api:check` |
| Build docs | `make docs-build` |
| Showcase example | `make example-build` then `make example-run` or `make example-render` |
| Gallery example | `make example-gallery-build` then `make example-gallery-run` |
| Objective-C example | `make example-objc-build` then `make example-objc-run` or `make example-objc-render` |
| Objective-C parity audit | `make objc-api-check` |
| Third-party notice check | `make third-party-check` |
| Release preparation | `make release-prepare VERSION=X.Y.Z` |

`make check` runs `Scripts/check.sh`. It builds, tests, and runs the repository static checks. Test and `xcodebuild` targets format output with `xcbeautify` when it is installed. Set `XCBEAUTIFY=<path>` to use another binary.

## Common workflows

### Add or change a public type

1. Write the failing Swift Testing test in the owning test target.
2. Implement the class, struct, or method in the owning source target.
3. Keep Three.js names, defaults, and behavior.
4. Add the doc comment and paired examples.
5. Update `skills/three-swift/references/api-mapping.md`.
6. Regenerate docs with `npm --prefix docs run docs:api`.
7. Run `make test-filter FILTER=<Suite>`, `make lint`, and `make build`.
8. Add the Objective-C facade when the type belongs to the public Objective-C surface.
9. Commit with a Conventional Commit message.

### Change the renderer or Metal layer

- Read `Sources/ThreeRenderMetal/SceneRenderer.swift`, `MetalRenderer.swift`, and `MetalContext.swift` first.
- Keep `MetalBox.swift` as the only `@unchecked Sendable` type.
- Run rendering tests and `make apple-platforms`.
- Add or update snapshot coverage when output pixels change.
- Check `make example-objc-build` when the facade changes.

### Change documentation

- Edit `docs/docs/` for current work. Do not edit files under `docs/versioned_docs/version-*` by hand.
- Keep `js` before `swift` in example pairs. Use an optional `typescript` block between them.
- Regenerate API pages with `npm --prefix docs run docs:api`.
- Run `make lint`, `npm --prefix docs run docs:api:check`, and `npm --prefix docs run build`.
- Snapshot releases with `npm --prefix docs run docs:version X.Y.Z`.

### Update the Three.js reference

1. Update the full commit hash in `THIRD_PARTY_NOTICES.md`.
2. Update `CHANGELOG.md`.
3. Refresh fixture `SOURCE.md` files and codec attribution entries.
4. Run `make third-party-check`.
5. Run the full test and platform gates before release.

### Prepare a release

Only `@xquezme` may create a release tag or publish a GitHub Release. Use `make release-prepare VERSION=X.Y.Z`, review changes, then `make release-verify VERSION=X.Y.Z` and `make release-tag VERSION=X.Y.Z`. Use `make release-publish VERSION=X.Y.Z` only as `@xquezme`.

## Three.js conversion

Use this section when you translate Three.js code into ThreeSwift. Conversion is part of the repository workflow; the references hold the detailed mapping.

### Quick translation table

| Three.js | Three.swift |
|---|---|
| `import * as THREE from 'three'` | `import ThreeSwift` |
| `new THREE.Scene()` | `Scene()` |
| `new THREE.PerspectiveCamera(fov, aspect, near, far)` | `PerspectiveCamera(fov, aspect, near, far)` |
| `new THREE.Mesh(geometry, material)` | `Mesh(geometry: geometry, material: material)` |
| `new THREE.BoxGeometry(1, 1, 1)` | `BoxGeometry(1, 1, 1)` |
| `new THREE.MeshStandardMaterial({ color: 0x00ff00 })` | `MeshStandardMaterial(parameters: .init(color: 0x00ff00))` |
| `new THREE.WebGLRenderer({ antialias: true })` | `MetalRenderer(parameters: .init(antialias: true))` |
| `new THREE.Color(0xff0000)` | `Color(0xff0000)` |
| `THREE.MathUtils.clamp(x, 0, 1)` | `MathUtils.clamp(x, 0, 1)` |
| `THREE.FrontSide` | `FrontSide` (or `.front`) |
| `camera.position.z = 5` | `camera.position.z = 5` |
| `renderer.render(scene, camera)` | `renderer.render(scene, camera)` |

### Translation workflow

1. Identify every `THREE.*` class and helper in the input.
2. Replace the import with `import ThreeSwift` or the owning module, such as `import ThreeMath`.
3. Translate declarations against the class-for-class API. Keep argument order, defaults, names, and units.
4. Put scene construction and mutation in `@MainActor` functions or types. Math value types are `Sendable` structs.
5. Translate `new X(parametersObject)` as `X(parameters: .init(...))`. Use a labeled initializer when one exists.
6. Convert browser loaders to async Swift calls. See [references/patterns.md](references/patterns.md).
7. Verify the result with a test, render, or snapshot.

### Conversion rules

- Keep matrix element order column-major and preserve `applyMatrix4` and `applyQuaternion` mutation behavior.
- Methods that return `this` in Three.js become `@discardableResult` mutating methods returning `Self`.
- `Vector3`, `Color`, and `Matrix4` are value types. Assignment copies them. Use `mesh.position.copy(v)` to change a node vector.
- Keep radians in math APIs. Use `MathUtils.degToRad` when input uses degrees.
- Hex colors use color management with linear-sRGB working space.
- Use typed `EventDispatcher` listeners. Use `MetalRenderer`, not `WebGLRenderer`.
- Use built-in materials first. For `ShaderMaterial` or `RawShaderMaterial`, see [references/shader-translation.md](references/shader-translation.md).
- Run `swift build -Xswiftc -warnings-as-errors` and a test or snapshot after translation.

### Conversion references

- [references/api-mapping.md](references/api-mapping.md): class and member mapping.
- [references/patterns.md](references/patterns.md): scenes, actors, math values, loaders, materials.
- [references/shader-translation.md](references/shader-translation.md): GLSL to MSL support.
- [references/known-differences.md](references/known-differences.md): known differences from Three.js.
- [references/troubleshooting.md](references/troubleshooting.md): common compiler and runtime errors.

## Install

See [INSTALL.md](INSTALL.md) for installing this skill in Claude Code, Codex, Cursor, Hermes, and other harnesses.