# Known differences from Three.js

ThreeSwift keeps Three.js class names, defaults, mutability, and behavior where Swift and Apple platforms allow it. These differences apply to translations.

- **Metal only.** The renderer uses Metal. `MetalRenderer` replaces `WebGLRenderer`. `WebGLRenderer` and `WebGPURenderer` are migration typealiases only where provided.
- **Main-actor scene graph.** Mutable reference objects are `@MainActor`. Value types are `Sendable` structs. Put scene graph work in `@MainActor` code.
- **Typed math.** Vectors, matrices, colors, and quaternions use Float32 simd storage. Angles use radians. The frame is right-handed Y-up. Matrices are column-major.
- **Value semantics.** Math types copy on assignment. Mutating methods return `Self` and are `@discardableResult`. Use `copy` or assign the local value back to a node property.
- **Async loaders.** Loaders expose `async` calls. Callback forms remain available where the Three.js API defines them.
- **Shader translation.** `ShaderMaterial` and `RawShaderMaterial` translate a supported GLSL ES 3.00 subset to MSL. Use `MetalShaderMaterial` for hand-written MSL. See `shader-translation.md`.
- **Coverage status.** Some Three.js features are reserved or planned. Check the status column in `api-mapping.md` before you translate a class.
- **Snapshots.** Golden images are recorded on macOS arm64. GPU rasterization and MSAA rounding differ across devices and OS versions. Record snapshots only locally.
