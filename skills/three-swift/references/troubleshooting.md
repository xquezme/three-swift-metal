# Troubleshooting

## "Call to main actor-isolated initializer in a synchronous nonisolated context"

Scene graph and material objects are `@MainActor`. Mark the enclosing function/method `@MainActor`, or hop with `await MainActor.run { ... }`. Pure math (`Vector3`, `Matrix4`, `Color`, `MathUtils`) is `nonisolated` and `Sendable`.

## "Cannot use mutating member on immutable value"

Math types are structs. Declare the local as `var`, or mutate the owning node's property directly (`mesh.position.set(...)`, `mesh.rotation.y = ...`). Assigning `let b = a` copies the vector; use `b.copy(a)` on the target when you mean mutation.

## "Cannot assign to property: 'self' is immutable" on struct properties

You are calling a mutating method on a `let` stored property of a struct. Use `var` for the container or use a method that returns a new value (`cross` → copy `crossVectors` into a `var`).

## Shader compilation fails with a source location

`ThreeError.shaderCompilation(material:defines:message:)` reports the material name, defines, and MSL diagnostics. Check for:
- `ShaderMaterial` GLSL constructs outside the supported subset (see `references/shader-translation.md`).
- Missing `uniform` entries referenced by the shader.
- `WebGLRenderer`-only extensions or built-in names not declared in the material's uniforms.
- Color-space mismatches (use `SRGBColorSpace` on sRGB textures).

When in doubt, replace the shader with `MetalShaderMaterial` and a hand-written MSL implementation.

## Loader callbacks never fire

Loaders complete on the main actor. Ensure the run loop is active (an app or a test awaiting the async call). Prefer `try await loader.loadAsync(url)` in Swift. Errors throw `ThreeError.loader(String)` or a loader-specific error.

## Rendering is blank

- Camera is in the scene? `scene.add(camera)` is not required for rendering, but `camera.updateProjectionMatrix()` must have run after changing FOV/aspect/near/far.
- Mesh is inside the frustum and `visible == true`.
- `material.side` matches your winding order (`DoubleSide` while debugging).
- `renderer.setSize` / `canvas.drawableSize` is non-zero.
- `scene.background` clear color is not covering a missing draw.

## Snapshots differ on another machine

GPU rasterization and MSAA rounding differ between devices and OS versions. Goldens are recorded on macOS 26 arm64. Loosen tolerance only with a documented reason; inspect the diff PNG and actual PNG written to `.build/snapshot-diffs/`. Never record snapshots in CI.

## Still stuck

Check `references/api-mapping.md` for the class name and status; the module doc comments carry paired Three.js/Swift examples. Read the closest migrated test for usage patterns.
