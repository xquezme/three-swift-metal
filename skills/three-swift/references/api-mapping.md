# API mapping — Three.js → ThreeSwift

Status values: `done` = migrated and tested, `in progress` = foundation shipped with remaining API pending, `planned` = API reserved, not yet shipped.

| Three.js () | ThreeSwift | Module | Status | Notes |
|---|---|---|---|---|
| `THREE.MathUtils` | `MathUtils` | `ThreeMath` | done | Static utility functions; `DEG2RAD`, `RAD2DEG`, seeded random, normalization helpers via `TypedArrayKind`, proper Euler via `ProperEulerOrder` |
| `THREE.Vector2` | `Vector2` | `ThreeMath` | done | Float32 `SIMD2<Float>` struct; mutations return `Self` |
| `THREE.Vector3` | `Vector3` | `ThreeMath` | done | Float32 `SIMD3<Float>` storage; mutation returns `Self`; camera projection via `CameraMatrixSource` |
| `THREE.Vector4` | `Vector4` | `ThreeMath` | done | Float32 `SIMD4<Float>` storage; `copy(_:)` accepts `Vector3` or `Vector4` |
| `THREE.Euler` | `Euler` | `ThreeMath` | done | Radians; `EulerOrder.xyz` default; change callbacks omitted for main-actor safety |
| `THREE.Quaternion` | `Quaternion` | `ThreeMath` | done | `simd_quatf` storage; flat array helpers; change callbacks omitted for main-actor safety |
| `THREE.Matrix2` | `Matrix2` | `ThreeMath` | done | Present math folder; column-major `elements` |
| `THREE.Matrix3` | `Matrix3` | `ThreeMath` | done | Column-major `elements` over `simd_float3x3`; deprecated `scale`/`rotate`/`translate` retained |
| `THREE.Matrix4` | `Matrix4` | `ThreeMath` | done | `simd_float4x4` storage, column-major; projection builders take `CoordinateSystem` |
| `THREE.Color` | `Color` | `ThreeMath` | done | Color-management aware; `Color.NAMES`; `getHSL`/`getRGB` use inout value targets |
| `THREE.ColorManagement` | `ColorManagement` | `ThreeMath` | done | Thread-safe global state; color-space definitions and conversions |
| `ColorConverter` (`examples/jsm/math/ColorConverter.js`) | `ColorConverter`, `ColorConverter.HSV` | `ThreeMath` | done | `setHSV`/`getHSV` with hue wrapping, clamping, achromatic handling, and linear working color space conversion |
| `ColorSpaces` (`examples/jsm/math/ColorSpaces.js`) | `DisplayP3ColorSpace`, `LinearDisplayP3ColorSpace`, `LinearRec2020ColorSpace`, `ExtendedSRGBColorSpace`, and `*Impl` definitions | `ThreeMath` | done | Display P3, linear Display P3, linear Rec.2020, and extended sRGB definitions with primaries, transfer, conversion matrices, luminance coefficients, and output configs |
| `ColorUtils` (`examples/jsm/utils/ColorUtils.js`) | `ColorUtils` | `ThreeMath` | done | `setKelvin` Tanner Helland color-temperature helper clamped to 1000–40000 K and converted from sRGB |
| `src/utils.js` | `arrayMin`, `arrayMax`, `getTypedArray`, `setConsoleFunction`, `getConsoleFunction`, `log`, `warn`, `error`, `warnOnce`, `ConsoleFunction` | `ThreeCore` / `ThreeTextures` | done | Numeric array helpers, typed-array lookup, custom console routing with `warnOnce` deduplication, and canvas element creation via `createCanvasElement` |
| Color-space definitions | `ColorSpaceDefinition` | `ThreeMath` | done | Nested `WorkingColorSpaceConfig` and `OutputColorSpaceConfig` structs |
| `THREE.SRGBColorSpace`, `LinearSRGBColorSpace`, `NoColorSpace` | `ColorSpace` | `ThreeMath` | done | Enum with raw string values and top-level compatibility constants |
| `THREE.LinearTransfer`, `THREE.SRGBTransfer` | `ColorTransfer` | `ThreeMath` | done | Enum with top-level compatibility constants |
| `Euler.order` strings | `EulerOrder` | `ThreeMath` | done | Raw values match Three.js order strings |
| `THREE.WebGLCoordinateSystem`, `WebGPUCoordinateSystem` | `CoordinateSystem` | `ThreeMath` | done | Enum plus top-level compatibility constants |
| `THREE.Spherical` | `Spherical` | `ThreeMath` | done | Supporting struct for `Vector3.setFromSpherical` |
| `THREE.Cylindrical` | `Cylindrical` | `ThreeMath` | done | Supporting struct for `Vector3.setFromCylindrical` |
| `BufferAttribute` input | `BufferAttributeReadable` | `ThreeMath` | done | Protocol keeps math independent; includes `count`; `ThreeCore.BufferAttribute` conforms |
| `Camera` matrices input | `CameraMatrixSource` | `ThreeMath` | done | Protocol used by `Vector3.project`/`unproject` and `FrustumArray`; includes coordinate system and reversed depth; `ThreeObjects.Camera` conforms |
| `THREE.Box2` | `Box2` | `ThreeMath` | done | Float32 value type; target arguments are `inout` |
| `THREE.Line3` | `Line3` | `ThreeMath` | done | Float32 value type; target arguments are `inout` |
| `THREE.Box3` | `Box3` | `ThreeMath` | done | Float32 value type; object bounds via `Object3DBoundsSource`; JSON via nested `Box3.JSON` |
| `THREE.Sphere` | `Sphere` | `ThreeMath` | done | Float32 value type; JSON via nested `Sphere.JSON` |
| `THREE.Ray` | `Ray` | `ThreeMath` | done | Float32 value type; intersection helpers write to `inout` targets |
| `THREE.Plane` | `Plane` | `ThreeMath` | done | Float32 value type; JSON via nested `Plane.JSON` |
| `THREE.Frustum` | `Frustum` | `ThreeMath` | done | Six `Plane` value array; objects and sprites via source protocols |
| `THREE.FrustumArray` | `FrustumArray` | `ThreeMath` | done | Reuses a frustum pool; array cameras via `ArrayCameraSource` |
| `THREE.Triangle` | `Triangle` | `ThreeMath` | done | Static helpers and `inout` target vectors |
| `THREE.SphericalHarmonics3` | `SphericalHarmonics3` | `ThreeMath` | done | Nine `Vector3` coefficients; flat array helpers |
| `THREE.DataUtils` | `DataUtils` | `ThreeMath` | done | Half-float conversions return `UInt16` bit patterns and accept `UInt16` |
| `THREE.Interpolant` | `Interpolant` | `ThreeMath` | done | Protocol with default seek/caching behavior; concrete interpolants are structs |
| `THREE.CubicInterpolant` | `CubicInterpolant` | `ThreeMath` | done | Hermite cubic spline with ending modes |
| `THREE.DiscreteInterpolant` | `DiscreteInterpolant` | `ThreeMath` | done | Holds the preceding sample value |
| `THREE.LinearInterpolant` | `LinearInterpolant` | `ThreeMath` | done | Linearly blends neighboring samples |
| `THREE.QuaternionLinearInterpolant` | `QuaternionLinearInterpolant` | `ThreeMath` | done | SLERP through `Quaternion.slerpFlat` |
| `THREE.ZeroCurvatureEnding`, `ZeroSlopeEnding`, `WrapAroundEnding` | `InterpolantEnding` | `ThreeMath` | done | Enum raw values match Three.js plus top-level compatibility constants |
| Interpolant settings object | `InterpolantSettings` | `ThreeMath` | done | `endingStart` and `endingEnd` |
| `Object3D` bounds input | `Object3DBoundsSource` | `ThreeMath` | done | Protocol used by `Box3` and `Frustum`; `Object3D` conforms through bounds-prefixed hooks (`boundsChildren`, `boundsBoundingBox`, `boundsPositionAttribute`) | 
| `Sprite` frustum input | `SpriteFrustumSource` | `ThreeMath` | done | Protocol used by `Frustum`; `Sprite` conforms |
| `ArrayCamera` input | `ArrayCameraSource` | `ThreeMath` | done | Protocol used by `FrustumArray`; requirement is `cameraSources`; `ArrayCamera` conforms |
| `THREE.EventDispatcher` | `EventDispatcher` | `ThreeCore` | done | Closure listeners return `EventListener` tokens; `Event` carries typed subscript access and `target` |
| `THREE.Object3D` | `Object3D` | `ThreeCore` | done | `@MainActor` class; transforms, hierarchy, layers, events, render callbacks, `raycast` override hook |
| `THREE.Scene` | `Scene` | `ThreeObjects` | done | `background: (any SceneBackground)?`, `fog: (any SceneFog)?`, environment, rotations, `autoUpdate`, typed JSON values |
| `THREE.Group` | `Group` | `ThreeObjects` | done | `@ThreeFlag("isGroup")` |
| `THREE.Mesh` | `Mesh` | `ThreeObjects` | done | `@ThreeFlag("isMesh")`; `materialArray` represents material arrays; morph targets, bounds hooks, raycast |
| `THREE.Points` | `Points` | `ThreeObjects` | done | `@ThreeFlag("isPoints")`; `materialArray`; points raycast threshold |
| `THREE.Line` | `Line` | `ThreeObjects` | done | `@ThreeFlag("isLine")`; `materialArray`; line distances and segment raycast |
| `THREE.LineSegments` | `LineSegments` | `ThreeObjects` | done | `@ThreeFlag("isLineSegments")`; pair drawing and distances |
| `THREE.LineLoop` | `LineLoop` | `ThreeObjects` | done | `@ThreeFlag("isLineLoop")`; closes loop during raycast |
| `THREE.Sprite` | `Sprite` | `ThreeObjects` | done | `@ThreeFlag("isSprite")`; shared billboard geometry, center, camera-dependent raycast |
| `THREE.LOD` | `LOD` | `ThreeObjects` | done | Levels with hysteresis, visibility update, clone/copy, JSON |
| `THREE.Bone` | `Bone` | `ThreeObjects` | done | `@ThreeFlag("isBone")` |
| `THREE.Skeleton` | `Skeleton` | `ThreeObjects` | done | Bone matrices, inverses, pose, update, bone texture, JSON |
| `THREE.SkinnedMesh` | `SkinnedMesh` | `ThreeObjects` | done | Binding, bone transforms, skin weight normalization, skinned bounds and raycast |
| `THREE.InstancedMesh` | `InstancedMesh` | `ThreeObjects` | done | Matrices, colors, morph texture, bounds, raycast, dispose; Metal renderer instanced draw path with cached per-instance matrix/color buffers, count-limited draws, union-bounds culling, and instanced shadow casters; `ShaderMaterial`, morph targets, and skinning deferred for instanced draws |
| `THREE.ClippingGroup` | `ClippingGroup` | `ThreeObjects` | done | `@ThreeFlag("isClippingGroup")`; clipping plane properties |
| `THREE.BatchedMesh` | `BatchedMesh` | `ThreeObjects` | done | `@ThreeFlag("isBatchedMesh")`; pooled vertex/index buffers (16/32-bit index switch), geometry add/replace/delete/optimize, instance add/delete/count resizing, matrices, RGB/RGBA colors, visibility, geometry reassignment, geometry ranges, per-geometry/instance bounds, raycast with `batchId`, custom sort, multi-draw and merged draw range computation, copy/clone, JSON round-trip, dispose; typed `BatchedMeshError` failures; Metal renderer draws active ranged instances from pooled buffers with per-instance transforms/colors, visibility/culling/sorting, transparent sorting, and shadow casting, issuing one draw per multi-draw range rather than hardware indirect commands; material arrays, wireframe, and `ShaderMaterial` deferred |
| `BatchedMesh` errors | `BatchedMeshError` | `ThreeObjects` | done | Typed `LocalizedError` matching Three.js `THREE.BatchedMesh` messages for capacity, geometry consistency, reserved space, identifier validation, and resize failures |
| `THREE.Camera` | `Camera` | `ThreeObjects` | done | `@ThreeFlag("isCamera")`; matrices, coordinate system, reversed depth, scale-free view matrix |
| `THREE.PerspectiveCamera` | `PerspectiveCamera` | `ThreeObjects` | done | Field of view, zoom, film gauge, focus, view offset, projection update, raycast conformance |
| `THREE.OrthographicCamera` | `OrthographicCamera` | `ThreeObjects` | done | Frustum planes, zoom, view offset, projection update, raycast conformance |
| `THREE.ArrayCamera` | `ArrayCamera` | `ThreeObjects` | done | `cameras`/`subCameras`, multiview flag, `ArrayCameraSource` conformance |
| `THREE.CubeCamera` | `CubeCamera` | `ThreeObjects` | done | Six face cameras, coordinate-system orientation, `onRender` hook in place of renderer update |
| `THREE.StereoCamera` | `StereoCamera` | `ThreeObjects` | done | Left/right eye cameras, cached off-axis projections |
| Camera view offset | `CameraView` | `ThreeObjects` | done | Sendable value type backing `view` on perspective and orthographic cameras |
| Scene background values | `SceneBackground` | `ThreeObjects` | done | Protocol conformed by `Color` and `Texture` |
| Scene fog values | `SceneFog` | `ThreeObjects` | done | Protocol conformed by `Fog` and `FogExp2` |
| `THREE.Fog` | `Fog` | `ThreeObjects` | done | `@ThreeFlag("isFog")`; linear fog with clone/JSON |
| `THREE.FogExp2` | `FogExp2` | `ThreeObjects` | done | `@ThreeFlag("isFogExp2")`; density, clone/JSON |
| `THREE.Light` | `Light` | `ThreeObjects` | done | `@ThreeFlag("isLight")`; color/intensity, copy/JSON |
| `THREE.AmbientLight` | `AmbientLight` | `ThreeObjects` | done | `@ThreeFlag("isAmbientLight")` |
| `THREE.DirectionalLight` | `DirectionalLight` | `ThreeObjects` | done | `@ThreeFlag("isDirectionalLight")`; target, shadow, dispose |
| `THREE.HemisphereLight` | `HemisphereLight` | `ThreeObjects` | done | `@ThreeFlag("isHemisphereLight")`; sky/ground colors |
| `THREE.PointLight` | `PointLight` | `ThreeObjects` | done | `@ThreeFlag("isPointLight")`; distance, decay, power, shadow |
| `THREE.RectAreaLight` | `RectAreaLight` | `ThreeObjects` | done | `@ThreeFlag("isRectAreaLight")`; width, height, power |
| `THREE.SpotLight` | `SpotLight` | `ThreeObjects` | done | `@ThreeFlag("isSpotLight")`; cone, penumbra, decay, map, target, shadow |
| `THREE.LightProbe` | `LightProbe` | `ThreeObjects` | done | `@ThreeFlag("isLightProbe")`; spherical harmonics payload |
| `THREE.LightShadow` | `LightShadow` | `ThreeObjects` | done | Camera, bias, map size, matrices, frustum, dispose, copy/clone, JSON |
| `THREE.DirectionalLightShadow` | `DirectionalLightShadow` | `ThreeObjects` | done | Orthographic shadow camera defaults |
| `THREE.PointLightShadow` | `PointLightShadow` | `ThreeObjects` | done | Perspective 90-degree shadow camera defaults |
| `THREE.SpotLightShadow` | `SpotLightShadow` | `ThreeObjects` | done | Focus, aspect, projection updates from spotlight cone |
| Bind modes | `BindMode` | `ThreeObjects` | done | Enum with `AttachedBindMode` and `DetachedBindMode` compatibility constants |
| `THREE.ArrowHelper` | `ArrowHelper` | `ThreeHelpers` | done | Line and cone children, shared geometries, `setDirection`, `setLength`, `setColor`, `copy`, `dispose` |
| `THREE.AxesHelper` | `AxesHelper` | `ThreeHelpers` | done | Line segments with vertex colors, `setColors`, `dispose` |
| `THREE.Box3Helper` | `Box3Helper` | `ThreeHelpers` | done | Visualizes a `Box3` value copy through `updateMatrixWorld`, `dispose` |
| `THREE.BoxHelper` | `BoxHelper` | `ThreeHelpers` | done | World bounds helper with `update()`, `setFromObject(_:)`, `copy`, `dispose` |
| `THREE.CameraHelper` | `CameraHelper` | `ThreeHelpers` | done | Frustum line segments, `pointMap`, `setColors`, `update()` for projection and coordinate-system changes, `dispose` |
| `THREE.DirectionalLightHelper` | `DirectionalLightHelper` | `ThreeHelpers` | done | Light plane and target line, optional color, `update()`, `dispose` |
| `THREE.GridHelper` | `GridHelper` | `ThreeHelpers` | done | Vertex-colored grid line segments with center line coloring, `dispose` |
| `THREE.HemisphereLightHelper` | `HemisphereLightHelper` | `ThreeHelpers` | done | Wireframe octahedron mesh with sky and ground vertex colors, `update()`, `dispose` |
| `THREE.PlaneHelper` | `PlaneHelper` | `ThreeHelpers` | done | Line outline and translucent plane mesh driven by a `Plane` value, `updateMatrixWorld`, `dispose` |
| `THREE.PointLightHelper` | `PointLightHelper` | `ThreeHelpers` | done | Wireframe sphere mesh following the light position, optional color, `update()`, `dispose` |
| `THREE.PolarGridHelper` | `PolarGridHelper` | `ThreeHelpers` | done | Sector and ring line segments with alternating colors, `dispose` |
| `THREE.SkeletonHelper` | `SkeletonHelper` | `ThreeHelpers` | done | Bone hierarchy line segments, `bones`, `setColors`, `updateMatrixWorld`, `dispose` |
| `THREE.SpotLightHelper` | `SpotLightHelper` | `ThreeHelpers` | done | Cone line segments from distance and angle, optional color, `update()`, `dispose` |
| `THREE.BoxGeometry` | `BoxGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, groups per face, `isBoxGeometry` |
| `THREE.BufferGeometry` | `BufferGeometry` | `ThreeGeometries` | done | Attributes via `any GeometryAttribute`, groups, draw range, bounds, normals, tangents, non-indexed conversion, JSON, dispose events, raycast helper |
| `THREE.BufferAttribute` | `BufferAttribute` | `ThreeCore` | done | `TypedArray` storage with float32/uint8/uint16/uint32 and sibling kinds; typed subclasses included |
| `THREE.Material` | `Material` | `ThreeMaterials` | done | Base material properties including typed `clippingPlanes: [Plane]?`, needsUpdate/version, `onBeforeCompile` with `ShaderSource`, `customProgramCacheKey`, `onBuild`, dispose event, copy/clone, JSON round-trip |
| `THREE.MeshBasicMaterial` | `MeshBasicMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct with all constructor keys |
| `THREE.MeshDepthMaterial` | `MeshDepthMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; depth packing enum |
| `THREE.MeshDistanceMaterial` | `MeshDistanceMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshLambertMaterial` | `MeshLambertMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshMatcapMaterial` | `MeshMatcapMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; `MATCAP` define |
| `THREE.MeshNormalMaterial` | `MeshNormalMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshPhongMaterial` | `MeshPhongMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.MeshStandardMaterial` | `MeshStandardMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct with all constructor keys; `STANDARD` define |
| `THREE.MeshPhysicalMaterial` | `MeshPhysicalMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; clearcoat, transmission, sheen, iridescence, dispersion, retroreflectivity, `reflectivity`/`ior` coupling |
| `THREE.MeshToonMaterial` | `MeshToonMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; `TOON` define |
| `THREE.PointsMaterial` | `PointsMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.LineBasicMaterial` | `LineBasicMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct |
| `THREE.LineDashedMaterial` | `LineDashedMaterial` | `ThreeMaterials` | done | Extends `LineBasicMaterial`; dash, gap, and scale parameters |
| `THREE.SpriteMaterial` | `SpriteMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; transparent by default |
| `THREE.ShadowMaterial` | `ShadowMaterial` | `ThreeMaterials` | done | Nested `Parameters` struct; transparent by default |
| `THREE.ShaderMaterial` | `ShaderMaterial` | `ThreeMaterials` | done | Uniform dictionary over `ThreeCore.Uniform`, clone/JSON uniform serialization, `Extensions`, GLSL version enum; rendered in `MetalRenderer` for `Mesh` objects through `ThreeShaderTranspiler` with built-in declarations, MSL-aligned uniform packing, and `sampler2D` texture bindings; transpiler coverage includes user functions, loops, arrays, structs, `const`, full GLSL value types, conditionals, built-ins, and top-level `in`/`out` syntax |
| `THREE.RawShaderMaterial` | `RawShaderMaterial` | `ThreeMaterials` | done | Extends `ShaderMaterial`; rendered in `MetalRenderer` with verbatim GLSL source through `ThreeShaderTranspiler` (explicit uniform/attribute declarations required), using the same expanded GLSL coverage |
| Custom shader GLSL translation | `ShaderTranspiler`, `TranspiledShader`, `ShaderValueType`, `ShaderUniform`, `ShaderAttribute`, `ShaderVarying`, `ShaderSampler` | `ThreeShaderTranspiler` | done | Pure-Swift GLSL ES 3.00 translator with preprocessing, functions, loops, arrays, structs, `const`, full scalar/vector/matrix types, swizzle and index lvalues, compound assignments, built-in math/texture/derivative functions, GLSL ES 3.00 top-level `in`/`out`, source-located diagnostics, and extended metadata including array counts |
| Material class registry | `Materials` | `ThreeMaterials` | done | Creates built-in materials by Three.js type name |
| `THREE.FrontSide`, `BackSide`, `DoubleSide` | `Side` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NoBlending` … `MaterialBlending` | `Blending` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.AddEquation` … `MaxEquation` | `BlendEquation` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.ZeroFactor` … `OneMinusConstantAlphaFactor` | `BlendFactor` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NeverDepth` … `NotEqualDepth` | `DepthFunc` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.MultiplyOperation`, `MixOperation`, `AddOperation` | `CombineOperation` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.BasicDepthPacking` … `RGDepthPacking` | `DepthPacking` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.TangentSpaceNormalMap`, `ObjectSpaceNormalMap` | `NormalMapType` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.NeverStencilFunc` … `AlwaysStencilFunc` | `StencilFunc` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `THREE.ZeroStencilOp` … `InvertStencilOp` | `StencilOp` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| `Material.precision` strings | `Precision` | `ThreeMaterials` | done | String-backed enum with literal support |
| `THREE.GLSL1`, `GLSL3` | `GLSLVersion` | `ThreeMaterials` | done | Enum plus top-level compatibility constants |
| Color values in material parameters | `MaterialColorConvertible` | `ThreeMaterials` | done | Accepts `Color`, hex integers, and CSS strings |
| `onBeforeCompile` shader object | `ShaderSource` | `ThreeMaterials` | done | Sendable value type with vertex/fragment source and defines |
| `THREE.MeshBasicMaterial` (raw MSL escape hatch) | `MetalShaderMaterial` | `ThreeRenderMetal` | planned | Native Metal Shading Language material |
| `THREE.Texture` | `Texture` | `ThreeTextures` | done | Full property set, UV matrix update, `transformUv`, copy/clone, update ranges, `needsUpdate`/`needsPMREMUpdate` versions, dispose events, native `ImageSource` |
| `THREE.TextureSource` | `TextureSource` | `ThreeTextures` | done | Shared image source, dimensions, `dataReady`, `version`, `needsUpdate` |
| `THREE.ImageUtils` | `ImageUtils` | `ThreeTextures` | done | `getDataURL` for `CGImage`, `ImageSource`, and canvas snapshots through ImageIO; `sRGBToLinear` for CoreGraphics, byte data, and typed-array sources |
| `THREE.TextureUtils` | `TextureUtils` | `ThreeTextures` | done | `contain`, `cover`, `fill`, and `getByteLength` for uncompressed and PVRTC formats, plus top-level utility functions |
| TextureUtils errors | `TextureUtilsError` | `ThreeTextures` | done | Typed unknown-type and unsupported-format byte-length errors |
| `THREE.DataTexture` | `DataTexture` | `ThreeTextures` | done | `TypedArray` or raw `Data` constructor; nearest filters, no mipmaps, unpack alignment 1 |
| `THREE.DataArrayTexture` | `DataArrayTexture` | `ThreeTextures` | done | `wrapR`, `layerUpdates`, `addLayerUpdate`, `clearLayerUpdates` |
| `THREE.Data3DTexture` | `Data3DTexture` | `ThreeTextures` | done | `wrapR`, depth image source |
| `THREE.CubeTexture` | `CubeTexture` | `ThreeTextures` | done | Six-face image list, `images` alias, `flipY = false` |
| `THREE.DepthTexture` | `DepthTexture` | `ThreeTextures` | done | Depth/stencil formats, `compareFunction`, copy creates a fresh source |
| `THREE.CubeDepthTexture` | `CubeDepthTexture` | `ThreeTextures` | done | Six face descriptors, `isCubeDepthTexture` and `isCubeTexture` |
| `THREE.CompressedTexture` | `CompressedTexture` | `ThreeTextures` | done | Dimension image source, `TextureMipmap` list, no mipmap generation |
| `THREE.CompressedArrayTexture` | `CompressedArrayTexture` | `ThreeTextures` | done | `wrapR`, `layerUpdates`, depth image dimensions |
| `THREE.CompressedCubeTexture` | `CompressedCubeTexture` | `ThreeTextures` | done | Face `CompressedTexture` list stored as `ImageSource.compressedCube` |
| `THREE.CanvasTexture` | `CanvasTexture` | `ThreeTextures` | done | `Canvas2D` backend, immediate `needsUpdate` |
| `THREE.VideoTexture` | `VideoTexture` | `ThreeTextures` | done | `VideoFrameSource` over `AVPlayerItemVideoOutput`/`CVPixelBuffer`, linear filters, no mipmaps |
| `THREE.VideoFrameTexture` | `VideoFrameTexture` | `ThreeTextures` | done | `CVPixelBuffer` frames via `setFrame(_:)`, explicit updates |
| `THREE.FramebufferTexture` | `FramebufferTexture` | `ThreeTextures` | done | Native renderer copies framebuffer regions into the texture |
| `THREE.ExternalTexture` | `ExternalTexture` | `ThreeTextures` | done | External `MTLTexture` handle |
| `THREE.HTMLTexture` | `HTMLTexture` | `ThreeTextures` | done | Canvas-backed texture subclass with immediate upload and disabled mipmap generation; `createCanvasElement` helper |
| `THREE.NeverCompare` etc. | `DepthCompareFunction` | `ThreeTextures` | done | Depth comparison enum plus top-level compatibility constants |
| Texture image sources | `ImageSource` | `ThreeTextures` | done | `.cgImage`, `.pixelBuffer`, `.data`, `.typedArray`, `.dimensions`, `.canvas`, `.video`, `.images`, `.compressedCube` |
| Image dimensions | `ImageDimensions` | `ThreeTextures` | done | Width, height, and depth value type |
| Two-dimensional canvas input | `Canvas2D` | `ThreeTextures` | done | Protocol for drawing surfaces backed by `CGImage` snapshots |
| CoreGraphics canvas | `CGContextCanvas` | `ThreeTextures` | done | `CGContext` bitmap-backed `Canvas2D` |
| Video frame input | `VideoFrameSource` | `ThreeTextures` | done | `AVPlayerItemVideoOutput` polling and manual `CVPixelBuffer` frames |
| Texture mip level | `TextureMipmap` | `ThreeTextures` | done | Typed data plus width, height, and depth |
| `THREE.Source` (deprecated) | `Source` | `ThreeTextures` | done | Deprecated typealias for `TextureSource` |
| `THREE.AnimationMixer` | `AnimationMixer` | `ThreeAnimation` | done | `@MainActor`; extends `EventDispatcher`; accepts `Object3D` or `AnimationObjectGroup` through `AnimationRoot`; clip actions, uncache, stats, events, looping and warping |
| `THREE.AnimationAction` | `AnimationAction` | `ThreeAnimation` | done | Playback control, loop modes, weights, time scales, fading, cross-fades, warping, mixer/root access |
| `THREE.AnimationClip` | `AnimationClip` | `ThreeAnimation` | done | Duration, tracks, `resetDuration`, `trim`, `optimize`, `validate`, `setInterpolation`-style track JSON, parse, morph target sequence factories, clone and `findByName` |
| `THREE.AnimationObjectGroup` | `AnimationObjectGroup` | `ThreeAnimation` | done | Shared animation state for multiple objects with `add`, `remove`, `uncache`, live subscription lists and stats |
| `THREE.AnimationUtils` | `AnimationUtils` | `ThreeAnimation` | done | `arraySlice`, `getKeyframeOrder`, `sortedArray`, `flattenJSON`, `subclip`, `makeClipAdditive`, tangent checks; clip operations are `@MainActor` |
| `THREE.KeyframeTrack` | `KeyframeTrack` | `ThreeAnimation` | done | Base track with typed value storage, `ValueTypeName`, `DefaultInterpolation`, interpolant factories, shift/scale/trim/validate/optimize/clone/JSON |
| `THREE.BooleanKeyframeTrack` | `BooleanKeyframeTrack` | `ThreeAnimation` | done | Discrete boolean track; `values: [Bool]` |
| `THREE.ColorKeyframeTrack` | `ColorKeyframeTrack` | `ThreeAnimation` | done | Color track with flat value buffer |
| `THREE.NumberKeyframeTrack` | `NumberKeyframeTrack` | `ThreeAnimation` | done | Numeric track with flat value buffer |
| `THREE.QuaternionKeyframeTrack` | `QuaternionKeyframeTrack` | `ThreeAnimation` | done | Linear interpolant uses `ThreeMath.QuaternionLinearInterpolant` |
| `THREE.StringKeyframeTrack` | `StringKeyframeTrack` | `ThreeAnimation` | done | Discrete string track; `values: [String]` |
| `THREE.VectorKeyframeTrack` | `VectorKeyframeTrack` | `ThreeAnimation` | done | Vector track with flat value buffer |
| `THREE.PropertyBinding` | `PropertyBinding` | `ThreeAnimation` | done | Typed path parsing and binding for Object3D, Material, morph target, material array, and skeleton bone properties; includes `Composite` over `AnimationObjectGroup` |
| `THREE.PropertyMixer` | `PropertyMixer` | `ThreeAnimation` | done | Weighted accumulation, lerp/slerp/select mixing, additive accumulation, original-state save/restore |
| `THREE.PropertyBinding.Composite` | `PropertyBinding.Composite` | `ThreeAnimation` | done | Binding target over all active objects in an `AnimationObjectGroup` |
| `THREE.AnimationObjectGroup` binding list | `PropertyBindingList` | `ThreeAnimation` | done | Live reference list returned by object-group subscriptions |
| Property binding target | `PropertyBindingTarget` | `ThreeAnimation` | done | Protocol implemented by `PropertyBinding` and `PropertyBinding.Composite` |
| Animation root | `AnimationRoot` | `ThreeAnimation` | done | Protocol implemented by `Object3D` and `AnimationObjectGroup`; supplies `uuid` |
| `THREE.LoopOnce`, `LoopRepeat`, `LoopPingPong` | `LoopMode` | `ThreeAnimation` | done | Enum with raw values matching Three.js plus top-level compatibility constants |
| `THREE.InterpolateDiscrete`, `Linear`, `Smooth`, `Bezier` | `InterpolationMode` | `ThreeAnimation` | done | Enum plus top-level compatibility constants |
| `THREE.NormalAnimationBlendMode`, `AdditiveAnimationBlendMode` | `AnimationBlendMode` | `ThreeAnimation` | done | Enum plus top-level compatibility constants |
| `THREE.BezierInterpolant` | `BezierInterpolant` | `ThreeAnimation` | done | Cubic Bezier interpolant with tangent control points, conforming to `ThreeMath.Interpolant` |
| Keyframe track Bezier settings | `KeyframeTrackSettings` | `ThreeAnimation` | done | `inTangents` and `outTangents` value arrays |
| Animation errors | `AnimationError` | `ThreeAnimation` | done | Message-carrying `Error` value type for parsing and track validation failures |
| `THREE.OrbitControls` | `OrbitControls` | `ThreeControls` | done | Orbit/dolly/pan, damping, limits, auto-rotate, keys, touch modes; `ControlsHost` and explicit event handlers; emits `change`/`objectChange`, `start`, and `end` |
| `THREE.MapControls` | `MapControls` | `ThreeControls` | done | Extends `OrbitControls`; map presets, screen-space panning disabled, world-plane pan |
| `THREE.TrackballControls` | `TrackballControls` | `ThreeControls` | done | Orbit/zoom/pan without a fixed up vector, damping, touch zoom-pan, roll, distance/zoom limits; `keyCodes` array replaces `keys` |
| `THREE.FlyControls` | `FlyControls` | `ThreeControls` | done | Keyboard and pointer flight, drag-to-look, auto-forward, `update(delta:)` |
| `THREE.FirstPersonControls` | `FirstPersonControls` | `ThreeControls` | done | Damped first-person movement and look, height speed, vertical constraints, `lookAt`, `update(delta:)` |
| `THREE.DragControls` | `DragControls` | `ThreeControls` | done | Raycast picking, pan/rotate modes, transform groups, hover and drag events |
| `THREE.PointerLockControls` | `PointerLockControls` | `ThreeControls` | done | Pointer lock via `ControlsHost`, look limits, `moveForward`/`moveRight`, `getObject`, `getDirection` |
| `THREE.TransformControls` | `TransformControls` | `ThreeControls` | done | Gizmo scene graph (arrows, rings, planes, pickers, helper lines), raycast axis selection, world/local translate/rotate/scale, snapping, axis limits, show flags, colors, attach/detach, reset, and `change`/`mouseDown`/`mouseUp`/`objectChange`/`dragging-changed` events; explicit pointer handlers via `ControlsHost` and `EventDispatcher` |
| `THREE.ArcballControls` | `ArcballControls` | `ThreeControls` | done | Virtual trackball rotation, pan, zoom, and FOV wheel, touch rotation and pinch, mouse action bindings, optional scene gizmo rings, state save/reset, and `start`/`change`/`end` events; advanced focus/damping animations, clipboard state, and grid visuals are documented differences |
| `THREE.WebGLRenderer` | `MetalRenderer` | `ThreeRenderMetal` | in progress | Metal only; includes `Parameters` options (including `shadowMapEnabled`), offscreen/layer canvases, clear, RGBA8 readback, pipeline/buffer caches, test triangle rendering, render-target switching (`setRenderTarget(_:)`, `renderTarget`) with `readRenderTargetPixels(_:)`, `renderer.shadowMap` configuration (`ShadowMapConfig`, `ShadowMapType`), and `render(_:_:)` for `Mesh` with `MeshBasicMaterial`, `MeshLambertMaterial`, `MeshPhongMaterial`, `MeshStandardMaterial`, `MeshPhysicalMaterial` (clearcoat, transmission, IOR, attenuation, specular basics), `MeshNormalMaterial`, `MeshDepthMaterial`, `MeshDistanceMaterial`, `MeshToonMaterial`, `MeshMatcapMaterial`, `ShadowMaterial`, `ShaderMaterial`, and `RawShaderMaterial`, `InstancedMesh` and `BatchedMesh` with per-instance transforms/colors, visibility/culling/sorting, and shadow casting, `Line`/`LineSegments`/`LineLoop` with `LineBasicMaterial` and `LineDashedMaterial`, `Points` with `PointsMaterial`, and `Sprite` with `SpriteMaterial` (depth, culling, transforms, vertex colors and alpha, wireframe edges, alpha test, transparent blending, map/emissive/roughness/metalness/specular/alpha/AO/light/normal/bump/displacement/gradient/matcap/clearcoat/transmission textures with UV-set channel selection, background colors and textures, environment maps via `PMREMGenerator`, linear/exp2 fog, ambient/hemisphere/directional/point/spot lights up to four per type, directional, spot, and point light cube shadow maps with Basic/PCF/PCFSoft sampling, shadow map cache/resizing, custom GLSL transpiled to MSL with built-in declarations, per-stage packed uniform buffers, and `sampler2D` texture bindings with white fallback); instanced/batched `ShaderMaterial`, morph targets, skinning, multi-material groups, and remaining scene features pending; migration typealias `WebGLRenderer` |
| `renderer.shadowMap` settings | `ShadowMapConfig` | `ThreeRenderMetal` | done | `enabled` (default `false`), `type` (`ShadowMapType`), `autoUpdate`, and `needsUpdate`; initialized from `MetalRenderer.Parameters.shadowMapEnabled`; directional, spot, and point light cube shadow maps for lights and meshes with `castShadow`/`receiveShadow` |
| `THREE.NoToneMapping` … `THREE.NeutralToneMapping` | `ToneMapping` | `ThreeRenderMetal` | done | Enum raw values match Three.js constants 0...7 plus top-level compatibility constants; `NoToneMapping`, `LinearToneMapping`, `ReinhardToneMapping`, `CineonToneMapping`, `ACESFilmicToneMapping`, `CustomToneMapping`, `AgXToneMapping`, and `NeutralToneMapping` |
| `renderer.toneMapping`, `renderer.toneMappingExposure` | `MetalRenderer.toneMapping`, `MetalRenderer.toneMappingExposure` | `ThreeRenderMetal` | done | Defaults `NoToneMapping` and `1`; applied in built-in material shaders when `Material.toneMapped` is true, before output color-space encoding; exposure is a uniform and updates without pipeline rebuilds; `Material.toneMapped = false` bypasses the operator |
| `THREE.BasicShadowMap` / `PCFShadowMap` / `PCFSoftShadowMap` | `ShadowMapType` | `ThreeRenderMetal` | done | `basic` (one tap), `pcf` (3x3 PCF), `pcfSoft` (center-weighted 3x3 PCF); raw values match Three.js constants 0/1/2 |
| Browser canvas target | `MetalCanvas` | `ThreeRenderMetal` | done | Main-actor protocol for drawables and render pass creation |
| Offscreen render target | `OffscreenMetalCanvas` | `ThreeRenderMetal` | done | Headless texture target; RGBA8 readback with BGRA swizzle and 256-byte aligned rows |
| `THREE.WebGLRenderTarget` GPU resources | `MetalRenderTarget` | `ThreeRenderMetal` | done | Fixed-size color and optional depth textures for `MetalRenderer.setRenderTarget(_:)`; sRGB/non-sRGB RGBA8 and RGBA16Float color formats, depth32Float/depth16Unorm/`.invalid` depth, optional mipmap generation, MSAA `sampleCount` (1/2/4/8 where supported) with multisample color/depth attachments and a resolved single-sample color texture for sampling and readback, and full-target RGBA8 readback |
| `THREE.WebGL3DRenderTarget`, `THREE.WebGLArrayRenderTarget` | `WebGL3DRenderTarget`, `WebGLArrayRenderTarget` | `ThreeCore` | done | 3D and array render target descriptors with depth, array attachment metadata, and clone support |
| `THREE.WebGLCubeRenderTarget` | `WebGLCubeRenderTarget`, `MetalCubeRenderTarget` | `ThreeRenderMetal` | done | Cube target surface with six-face cube texture, render-target flag, equirectangular conversion through `PMREMGenerator`, clear, and dispose |
| `THREE.WebGLUtils` | `WebGLUtils` | `ThreeRenderMetal` | done | Converts Three.js texture data types and color spaces to Metal pixel formats |
| `THREE.ShaderChunk`, `THREE.ShaderLib` | `ShaderChunk`, `ShaderLib` | `ThreeRenderMetal` | done | MSL shader chunk registry and built-in shader definition entries for structured custom-material tooling |
| `THREE.UniformsLib`, `THREE.UniformsUtils` | `UniformsLib`, `UniformsUtils` | `ThreeCore` | done | Shared uniform groups plus deep-copy, merge, and uniforms-group clone helpers |
| `THREE.WebXRController` | `WebXRController`, `WebXRControllerSpace`, `WebXRInputSource`, `WebXRPose`, `WebXRInputState` | `ThreeObjects` | done | Target-ray, grip, and hand controller spaces, connect/disconnect/move/pinch/grip events, typed poses, velocities, and hand joints |
| `CAMetalLayer` canvas | `CAMetalLayerCanvas` | `ThreeRenderMetal` | done | Layer wrapper conforming to `MetalCanvas`; configurable drawable count, display sync, and next-drawable timeout; optional MSAA canvas rendering through an internal multisample target; no AppKit/UIKit views |
| MetalKit platform view | `MTKViewCanvas`, `PlatformMetalView` | `ThreeRenderMetal` | done | `MTKView`-backed canvas, MSAA configuration, Retina drawable resizing, ProMotion/Reduce Motion frame pacing, multiple-display and screen-change refresh, and native iOS/macOS pointer, touch, key, scroll, pinch, and rotation events as `MetalViewEvent` values |
| Application lifecycle | `MetalAppLifecycle` | `ThreeRenderMetal` | done | Main-actor lifecycle state (`active`, `inactive`, `background`, `terminated`) with `AsyncStream` events for state changes, memory warnings, display configuration changes, and Reduce Motion accessibility changes |
| Display traits | `MetalDisplayTraits` | `ThreeRenderMetal` | done | Current `pixelScale`/`nativeScale` (Retina), `maximumFramesPerSecond` and `isProMotion` (ProMotion 120 Hz), `displayCount` (multiple monitors), `screenPixelSize`/`screenPointSize`, `isReduceMotionEnabled`, and `preferredFramesPerSecond` capped at 60 FPS under Reduce Motion |
| Platform render host | `MetalRenderHost` | `ThreeRenderMetal` | done | `MTKViewDelegate` host connecting `PlatformMetalView`, `MetalRenderer`, lifecycle pause/resume, display traits/Reduce Motion callbacks, frame callbacks, and memory/display hooks |
| Platform input events | `MetalPointerEvent`, `MetalKeyEvent`, `MetalScrollEvent`, `MetalGestureEvent`, `MetalViewEvent`, `MetalModifiers`, `MetalPoint`, `MetalPointerButton`, `MetalGestureKind` | `ThreeRenderMetal` | done | `Sendable` normalized event value types with view/pixel coordinates, buttons, gates/gestures, modifiers, pressure, and timestamps |
| Metal device capabilities and capture | `MetalDeviceCapabilities`, `MetalFrameCapture`, `MetalCaptureError` | `ThreeRenderMetal` | done | Device name, unified memory, working set, buffer and threadgroup limits, argument buffer and read-write texture tiers, sample counts, Apple/Mac GPU family support, ray tracing support, and `MTLCaptureManager` GPU trace capture |
| Frame timing concurrency | `MetalFrameMetrics`, `MetalFrameMetricsRecorder` | `ThreeRenderMetal` | done | Actor-isolated frame timestamp accumulation with frame count, min/max/average intervals, and FPS snapshots |
| Metal ray tracing | `MetalRayTracingScene`, `MetalRayTracingRay`, `MetalRayTracingHit`, `MetalRayTracingInstance`, `MetalRayTracingError` | `ThreeRenderMetal` | done | Hardware ray tracing with bottom-level triangle acceleration structures from `BufferGeometry`, top-level instance acceleration structures from scenes or explicit transforms, instanced-mesh expansion, compute `intersector<triangle_data, instancing>` ray queries, batch async trace results with barycentrics, primitive/instance/geometry indices, and mesh/geometry lookup |
| Metal heap allocation | `MetalHeapAllocator` | `ThreeRenderMetal` | done | `MTLHeap` wrapper for sub-allocating shared/private buffers and textures with size, used/committed byte accounting, alignment availability, and purgeable-state control |
| Metal binary archives | `MetalPipelineArchive`, `MetalBinaryArchiveError` | `ThreeRenderMetal` | done | `MTLBinaryArchive` wrapper for loading/serializing shader archives and adding render, compute, mesh render, library, and stitched-library pipeline functions |
| Metal async readback | `MetalTextureReadback` | `ThreeRenderMetal` | done | Sync and continuation-based async RGBA8/RGBA16F readback through shared/managed buffers with BGRA swizzle and 256-byte aligned rows |
| `THREE.WebGLCubeRenderTarget` GPU resources | `MetalCubeRenderTarget` | `ThreeRenderMetal` | done | Cube render target with six face textures and mipchain resolution, usable as `scene.environment`/material `envMap` after PMREM processing or direct face rendering |
| `THREE.PMREMGenerator` | `PMREMGenerator` | `ThreeRenderMetal` | done | Prefiltered mipmapped radiance environment generation from equirectangular texture, cubemap, or scene capture; GGX roughness mips, `fromEquirectangular`, `fromCubemap`, `fromScene`, `dispose` |
| Offscreen readback | `MetalReadback` | `ThreeRenderMetal` | done | Sendable width, height, and tightly packed RGBA8 pixels |
| Renderer errors | `MetalRenderError` | `ThreeRenderMetal` | done | Typed errors with shader/pipeline diagnostics |
| `THREE.WebGLRenderTarget` | `RenderTarget` | `ThreeCore` | done | Render target descriptor and texture attachment metadata; GPU texture ownership lives in `MetalRenderTarget` in `ThreeRenderMetal` |
| `THREE.EffectComposer` | `EffectComposer` | `ThreePostprocessing` | done | Ping-pong `MetalRenderTarget` buffers sized from the renderer canvas or a template target, optional `sampleCount` for MSAA buffers, pass chain management (`addPass`, `insertPass`, `removePass`, `isLastEnabledPass`), `renderToScreen` handling, buffer swaps, `setSize`, `setPixelRatio`, `reset`, and `dispose`; `MaskPass` stencil masking and the internal mask copy pass are omitted |
| `THREE.Pass` | `Pass` | `ThreePostprocessing` | done | Base pass with `enabled`, `needsSwap`, `clear`, `renderToScreen`, `setSize(width:height:)`, `render(renderer:writeBuffer:readBuffer:deltaTime:maskActive:)`, and `dispose()`; `@ThreeFlag("isPass")` |
| `FullScreenQuad` (`examples/jsm/postprocessing/Pass.js`) | `FullScreenQuad` | `ThreePostprocessing` | done | `PlaneGeometry(2, 2)` mesh with an orthographic clip-space camera; flips V for shader materials and render-target maps so Metal samples them upright |
| `THREE.RenderPass` | `RenderPass` | `ThreePostprocessing` | done | Renders `scene`/`camera` into the read buffer ( behavior) or the canvas with `needsSwap = false`, temporary clear color/alpha overrides, `clearDepth`, and single-material mesh `overrideMaterial`; scenes always clear color and depth in `MetalRenderer` |
| `THREE.ShaderPass` | `ShaderPass` | `ThreePostprocessing` | done | `ShaderPass.Shader` definition with `name`, cloned `uniforms`, `vertexShader`, `fragmentShader`, and `defines`; copy-style default vertex shader, `textureID` binding, `resolution` `Vector2` on `setSize`, and full-screen quad output; open class for effect pass subclasses; shader source uses `ThreeShaderTranspiler` coverage |
| `THREE.CopyShader` (`examples/jsm/shaders/CopyShader.js`) | `CopyShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse` and `opacity` uniforms plus `ShaderPass.Shader.copy`; copy GLSL fits the transpiler coverage |
| `THREE.ClearPass` | `ClearPass` | `ThreePostprocessing` | done | Clears color and optional depth on the read buffer or canvas with temporary clear color/alpha; no stencil attachment |
| `THREE.TexturePass` | `TexturePass` | `ThreePostprocessing` | done | Full-screen `MeshBasicMaterial` quad with `map`, `opacity`, and `premultiplyAlpha`; image textures and render-target textures both sample upright |
| `THREE.OutputPass`, `OutputShader` (`examples/jsm/postprocessing/OutputPass.js`, `examples/jsm/shaders/OutputShader.js`) | `OutputPass`, `OutputShader` | `ThreePostprocessing` | done | `toneMappingExposure` and `tDiffuse` uniforms; `OutputShader` supports linear, Reinhard, Cineon, ACES filmic, AgX, neutral, custom, and `SRGB_TRANSFER` defines; `OutputPass` enables sRGB transfer only for non-sRGB destinations because sRGB attachments encode in hardware |
| `THREE.UnrealBloomPass` (`examples/jsm/postprocessing/UnrealBloomPass.js`) | `UnrealBloomPass` | `ThreePostprocessing` | done | `strength`, `radius`, `threshold`, `resolution`, `clearColor`, five mip target pairs, bright target, separable blur materials with baked kernels, mip composite material, `bloomFactors`/`bloomTintColors`, and additive blend material metadata; scene and bloom are composited in one shader and copied into the read buffer to preserve `needsSwap = false` under the renderer's clear-on-render behavior |
| `THREE.LuminosityHighPassShader` (`examples/jsm/shaders/LuminosityHighPassShader.js`) | `LuminosityHighPassShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse`, `luminosityThreshold`, `smoothWidth`, `defaultColor`, and `defaultOpacity` plus `ShaderPass.Shader.luminosityHighPass` |
| `THREE.BloomPass` (`examples/jsm/postprocessing/BloomPass.js`) | `BloomPass` | `ThreePostprocessing` | done | `strength`, `kernelSize`, and `sigma` constructor, `blurX`/`blurY` constants, `combineUniforms`, `materialCombine`, `convolutionUniforms`, and `materialConvolution`; Gaussian convolution kernel baked into unrolled taps and scene plus blur composited into the read buffer |
| `THREE.ConvolutionShader` (`examples/jsm/shaders/ConvolutionShader.js`) | `ConvolutionShader` | `ThreePostprocessing` | done | Public shader definition with `tDiffuse`, `uImageIncrement`, `cKernel`, and kernel-size defines; Gaussian kernel weights are baked into the fragment shader (`init(sigma:kernelSize:)` rebakes) because uniform arrays and loops are outside the translator subset |
| `THREE.FXAAPass`, `FXAAShader` (`examples/jsm/postprocessing/FXAAPass.js`, `examples/jsm/shaders/FXAAShader.js`) | `FXAAPass`, `FXAAShader` | `ThreePostprocessing` | done | Unrolled FXAA edge search with `tDiffuse` and reciprocal `resolution`; `FXAAPass` sets `resolution` to `1/width, 1/height` on `setSize` |
| `THREE.FilmPass`, `FilmShader` (`examples/jsm/postprocessing/FilmPass.js`, `examples/jsm/shaders/FilmShader.js`) | `FilmPass`, `FilmShader` | `ThreePostprocessing` | done | `intensity`/`grayscale` constructor, `time` uniform advanced by frame delta, grain and grayscale shader; `ShaderPass.Shader.film` |
| `THREE.DotScreenPass`, `DotScreenShader` (`examples/jsm/postprocessing/DotScreenPass.js`, `examples/jsm/shaders/DotScreenShader.js`) | `DotScreenPass`, `DotScreenShader` | `ThreePostprocessing` | done | `center`/`angle`/`scale` constructor, `tSize` updated from read buffer in `render`, rotated pattern shader; `ShaderPass.Shader.dotScreen` |
| `THREE.RGBShiftShader` (`examples/jsm/shaders/RGBShiftShader.js`) | `RGBShiftShader`, `RGBShiftPass` | `ThreePostprocessing` | done | Public shader with `tDiffuse`, `amount`, and `angle` plus convenience pass with `amount`/`angle` properties; `ShaderPass.Shader.rgbShift` |
| `THREE.VignetteShader` (`examples/jsm/shaders/VignetteShader.js`) | `VignetteShader`, `VignettePass` | `ThreePostprocessing` | done | Eskil vignette with `offset`/`darkness` uniforms and convenience pass; `ShaderPass.Shader.vignette` |
| `THREE.GammaCorrectionShader` (`examples/jsm/shaders/GammaCorrectionShader.js`) | `GammaCorrectionShader`, `GammaCorrectionPass` | `ThreePostprocessing` | done | sRGB output transfer with piecewise branch per channel and convenience pass; `ShaderPass.Shader.gammaCorrection` |
| `THREE.ColorCorrectionShader` (`examples/jsm/shaders/ColorCorrectionShader.js`) | `ColorCorrectionShader`, `ColorCorrectionPass` | `ThreePostprocessing` | done | `powRGB`/`mulRGB`/`addRGB` uniforms with convenience pass properties; `ShaderPass.Shader.colorCorrection` |
| `THREE.AfterimagePass`, `AfterimageShader` (`examples/jsm/postprocessing/AfterimagePass.js`, `examples/jsm/shaders/AfterimageShader.js`) | `AfterimagePass`, `AfterimageShader` | `ThreePostprocessing` | done | `damp` property and uniforms, `compFsMaterial`/`copyFsMaterial`, internal `rgba16Float` ping-pong history buffers initialized black, with resize and disposal; `ShaderPass.Shader.afterimage` |
| `THREE.BokehPass`, `BokehShader` (`examples/jsm/postprocessing/BokehPass.js`, `examples/jsm/shaders/BokehShader.js`) | `BokehPass`, `BokehShader` | `ThreePostprocessing` | done | `focus`/`aperture`/`maxblur` constructor options, packed RGBA depth rendered through an internal override `ShaderMaterial`, 41-tap bokeh blur, `nearClip`/`farClip`/`aspect` updates, resize and disposal; `ShaderPass.Shader.bokeh` |
| `THREE.HorizontalTiltShiftShader`, `VerticalTiltShiftShader` (`examples/jsm/shaders`) | `HorizontalTiltShiftShader`, `VerticalTiltShiftShader`, `TiltShiftPass` | `ThreePostprocessing` | done | 9-tap tilt-shift shaders with `h`/`v` and `r` uniforms; convenience `TiltShiftPass(focus:)` runs both stages through an internal `rgba16Float` target and sets `h`/`v` from buffer size |
| `THREE.HalftonePass`, `HalftoneShader` (`examples/jsm/postprocessing/HalftonePass.js`, `examples/jsm/shaders/HalftoneShader.js`) | `HalftonePass`, `HalftoneShader` | `ThreePostprocessing` | done | `Parameters` matches the Three.js parameter keys; shape, radius, channel rotations, scatter, blending mode, greyscale, and disable supported; shader is generated as flattened GLSL with unrolled cell/sample taps; `setSize` updates `width`/`height` |
| `THREE.TechnicolorShader` (`examples/jsm/shaders/TechnicolorShader.js`) | `TechnicolorShader`, `TechnicolorPass` | `ThreePostprocessing` | done | Two-strip technicolor shader and convenience pass; `ShaderPass.Shader.technicolor` |
| `PixelationPass` (custom convenience; `RenderPixelatedPass.js` is not implemented) | `PixelationPass` | `ThreePostprocessing` | done | Quantizes UVs into `pixelSize` blocks over the read buffer; `setSize` updates `resolution`; Three.js `RenderPixelatedPass` with normal/depth edge targets is not implemented |
| `THREE.SobelOperatorShader` (`examples/jsm/shaders/SobelOperatorShader.js`) | `SobelOperatorShader`, `SobelPass` | `ThreePostprocessing` | done | 3x3 Sobel gradient magnitude with `resolution` uniform and convenience pass; `ShaderPass.Shader.sobelOperator` |
| `THREE.MaskPass`, `ClearMaskPass` (`examples/jsm/postprocessing/MaskPass.js`) | not implemented | `ThreePostprocessing` | planned | Stencil masking needs stencil attachments that `MetalRenderTarget` and `MetalRenderer` do not support yet; omitted rather than stubbed |
| `THREE.WebGPURenderer` | `NodeMetalRenderer` | `ThreeRenderNodeMetal` | planned | Node/TSL material graph lowered to MSL |

| `THREE.Clock` | `Clock` | `ThreeCore` | done | Injectable `now` provider for deterministic timing |
| `THREE.Timer` | `Timer` | `ThreeCore` | done | `connect()`/`disconnect()` retained as no-ops without DOM Page Visibility |
| `THREE.Audio` | `Audio` | `ThreeAudio` | done | `Object3D` subclass backed by `AVAudioPlayerNode` and `AVAudioPCMBuffer`; detune and playback rate use `AVAudioUnitTimePitch`; browser media element/stream source setters are not applicable |
| `THREE.AudioListener` | `AudioListener` | `ThreeAudio` | done | `Object3D` subclass with master volume mixer and optional filter; transform drives registered `AVAudioEnvironmentNode` panners |
| `THREE.AudioContext` | `AudioContext` | `ThreeAudio` | done | `AVAudioEngine` wrapper with shared static context, explicit `start()`/`startOffline(...)`, and offline `renderOffline(_:)` |
| `AudioContext.start/startOffline` failures | `AudioContextError` | `ThreeAudio` | done | Typed errors for unavailable audio hardware, invalid formats, start failures, and offline rendering failures |
| `THREE.PositionalAudio` | `PositionalAudio` | `ThreeAudio` | done | `Audio` subclass backed by `AVAudioEnvironmentNode`; distance model, reference distance, rolloff factor, and maximum distance map to attenuation parameters; directional cone values are retained on the object |
| `THREE.AudioAnalyser` | `AudioAnalyser` | `ThreeAudio` | done | `AnalyserNode` with Accelerate vDSP FFT; `getFrequencyData()`/`getAverageFrequency()` match , with forwarding helpers for Web Audio analysis methods and direct `process(_:)` for offline PCM |
| Web Audio `AnalyserNode` | `AnalyserNode` | `ThreeAudio` | done | `fftSize`, `frequencyBinCount`, `smoothingTimeConstant`, `minDecibels`, `maxDecibels`, byte/float frequency data, and time-domain data over offline PCM or live engine taps |
| `Audio.sourceType` | `AudioSourceType` | `ThreeAudio` | done | Enum raw values match Three.js source type strings |
| Web Audio `PannerNode.distanceModel` | `AudioDistanceModel` | `ThreeAudio` | done | Enum raw values match `linear`, `inverse`, and `exponential`; maps to AVAudioEnvironmentDistanceAttenuationModel |
| `THREE.Layers` | `Layers` | `ThreeCore` | done | Sendable 32-bit bitmask value type |
| `THREE.Uniform` | `Uniform` | `ThreeCore` | done | `UniformValue` protocol supplies cloning for math values |
| `THREE.UniformsGroup` | `UniformsGroup` | `ThreeCore` | done | `@ThreeFlag("isUniformsGroup")` |
| `THREE.BufferAttribute` | `BufferAttribute` | `ThreeCore` | done | Typed storage, normalization, update ranges, matrix transforms, JSON |
| `THREE.Int8BufferAttribute` | `Int8BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint8BufferAttribute` | `Uint8BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint8ClampedBufferAttribute` | `Uint8ClampedBufferAttribute` | `ThreeCore` | done | Clamps float inputs to 0...255 |
| `THREE.Int16BufferAttribute` | `Int16BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint16BufferAttribute` | `Uint16BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Int32BufferAttribute` | `Int32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Uint32BufferAttribute` | `Uint32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.Float16BufferAttribute` | `Float16BufferAttribute` | `ThreeCore` | done | Half-float values encoded through `UInt16` storage |
| `THREE.Float32BufferAttribute` | `Float32BufferAttribute` | `ThreeCore` | done | Typed storage convenience subclass |
| `THREE.GLBufferAttribute` | `GLBufferAttribute` | `ThreeCore` | done | External buffer handle is `AnyObject?`; native type and element size retained |
| `THREE.InterleavedBuffer` | `InterleavedBuffer` | `ThreeCore` | done | Shared `TypedArrayBuffer` views; clone context preserves shared ranges |
| `THREE.InterleavedBufferAttribute` | `InterleavedBufferAttribute` | `ThreeCore` | done | De-interleaving clone; shared clone context |
| `THREE.InstancedBufferAttribute` | `InstancedBufferAttribute` | `ThreeCore` | done | `@ThreeFlag("isInstancedBufferAttribute")` |
| `THREE.InstancedInterleavedBuffer` | `InstancedInterleavedBuffer` | `ThreeCore` | done | `@ThreeFlag("isInstancedInterleavedBuffer")` |
| `THREE.Raycaster` | `Raycaster` | `ThreeCore` | done | Intersection hook via `Object3D.raycast(_:_:)`; camera via `RaycasterCamera` |
| `Raycaster` camera input | `RaycasterCamera` | `ThreeCore` | done | Protocol keeps cameras in `ThreeObjects` independent |
| `Raycaster` XR controller input | `RaycasterXRController` | `ThreeCore` | done | Minimal `matrixWorld` provider |
| `Raycaster` face payload | `RaycastFace` | `ThreeCore` | done | Sendable face marker protocol for intersections |
| `THREE.RenderTarget` | `RenderTarget` | `ThreeCore` | done | Descriptor with `Options`, attachments, depth texture association, copy/clone |
| `THREE.RenderTarget3D` | `RenderTarget3D` | `ThreeCore` | done | 3D texture attachments |
| Render target attachment | `RenderTargetTexture` | `ThreeCore` | done | Lightweight attachment descriptor until `ThreeTextures` lands |
| `THREE.Loader` | `Loader` | `ThreeCore` | done | Base class with request settings, `load`/`parse` abstract entry points |
| `THREE.LoadingManager` | `LoadingManager` | `ThreeCore` | done | Item lifecycle, URL modifier, regex handlers, abort controller |
| `THREE.Cache` | `Cache` | `ThreeCore` | done | Global static cache gated by `enabled` |
| `THREE.LoaderUtils` | `LoaderUtils` | `ThreeLoaders` | done | `extractUrlBase`, `resolveURL`, and charset-aware `decodeText` |
| `THREE.FileLoader` | `FileLoader` | `ThreeLoaders` | done | `URLSession` HTTP(S) and local file reads; text/arraybuffer/json/blob responses; `document` reported as not applicable |
| `Loader` failures | `LoaderError` | `ThreeLoaders` | done | Message-carrying `Sendable` `Error` value reported by loaders |
| `THREE.ImageLoader` | `ImageLoader` | `ThreeLoaders` | done | ImageIO/CoreGraphics decoding to `ImageSource` |
| `THREE.ImageBitmapLoader` | `ImageBitmapLoader` | `ThreeLoaders` | done | Adaptive image loader over `ImageIO`; `Cache`-backed concurrent request sharing; `abort()` cancels tasks |
| `ImageBitmapLoader` options | `ImageBitmapOptions` | `ThreeLoaders` | done | Native mapping of browser decode options; resize and vertical flip are applied through ImageIO/CoreGraphics |
| `THREE.TextureLoader` | `TextureLoader` | `ThreeLoaders` | done | Loads a `Texture` through `ImageLoader` |
| `THREE.CubeTextureLoader` | `CubeTextureLoader` | `ThreeLoaders` | done | Six face images into a sRGB `CubeTexture` |
| `THREE.DataTextureLoader` | `DataTextureLoader` | `ThreeLoaders` | done | Abstract base with nested `TexData` parse hook, `createDataTexture`, and `DataTexture` application |
| `THREE.CompressedTextureLoader` | `CompressedTextureLoader` | `ThreeLoaders` | done | Abstract base with nested `TexData` parse hook, single-image/cubemap and face-array loading |
| `THREE.AudioLoader` | `AudioLoader` | `ThreeLoaders` | done | `AVAudioFile` decoding to `AVAudioPCMBuffer` |
| `THREE.AnimationLoader` | `AnimationLoader` | `ThreeLoaders` | done | Parses `AnimationClip` JSON through `AnimationClip.parse(_:)` |
| `THREE.BufferGeometryLoader` | `BufferGeometryLoader` | `ThreeLoaders` | done | Attributes, instanced attributes, interleaved buffers, indices, morph targets, groups, bounding spheres |
| `THREE.MaterialLoader` | `MaterialLoader` | `ThreeLoaders` | done | Uses the `Materials` registry plus `registerMaterial`; injectable texture dictionary; round-trips material JSON |
| `THREE.ObjectLoader` | `ObjectLoader` | `ThreeLoaders` | done | Full Object/Scene JSON parsing for scenes, objects, cameras, lights, materials, geometries, textures, skeletons, animations, and image loading |
| `THREE.STLLoader` | `STLLoader` | `ThreeLoaders` | done | ASCII and binary STL (including Magics header colors and ASCII solid groups) to non-indexed `BufferGeometry` |
| `THREE.PLYLoader` | `PLYLoader` | `ThreeLoaders` | done | ASCII and binary little/big-endian PLY with standard/custom property mappings, face triangulation, and per-face attributes |
| `THREE.TGALoader` | `TGALoader` | `ThreeLoaders` | done | Uncompressed and RLE true-color, grayscale, and colormapped TGA (8/16/24/32-bit) decoded to RGBA8 `DataTexture` data |
| `THREE.HDRLoader` | `HDRLoader` | `ThreeLoaders` | done | Radiance RGBE `.hdr` decoding (flat and RLE scanlines) to linear half-float or float `DataTexture` data; header/gamma/exposure exposed on `TexData` |
| `THREE.RGBELoader` | `RGBELoader` | `ThreeLoaders` | done | Deprecated  alias subclass of `HDRLoader` with the same behavior |
| `THREE.MTLLoader` | `MTLLoader` | `ThreeLoaders` | done | Parses MTL text into a `MaterialCreator`; material options, colors, opacity, shininess, and map parameters |
| `MTLLoader~MaterialOptions` | `MTLLoader.MaterialOptions` | `ThreeLoaders` | done | Side, wrapping, RGB normalization, zero-RGB filtering, and transparency inversion options |
| `MTLLoader~MaterialCreator` | `MaterialCreator` | `ThreeLoaders` | done | Creates `MeshPhongMaterial` instances; `create`, `preload`, `setMaterials`, `getAsArray`, `getTextureParams`, and open `loadTexture` hook |
| `THREE.OBJLoader` | `OBJLoader` | `ThreeLoaders` | done | Parses OBJ text into a `Group` of `Mesh`, `LineSegments`, and `Points` with positions, normals, UVs, colors, material groups, negative indices, and attached `MaterialCreator` |
| `THREE.GLTFLoader` | `GLTFLoader` | `ThreeLoaders` | done | Parses `.gltf` JSON and `.glb` binary containers into scenes, meshes, PBR/unlit materials, textures, cameras, punctual lights, skins, and animations; supports embedded data URIs, GLB binary chunks, and external resources through `FileLoader` |
| `GLTFLoader` result | `GLTF` | `ThreeLoaders` | done | Carries the selected scene, all scenes, cameras, animations, raw asset metadata, parser, and user data |
| `GLTFLoader` errors | `GLTFError` | `ThreeLoaders` | done | Typed `Sendable` errors for invalid containers, unsupported versions and required extensions, malformed JSON, missing resources, invalid data, and image decoding failures |
| `THREE.FBXLoader` | `FBXLoader` | `ThreeLoaders` | done | Binary FBX 6400+ and ASCII FBX 7000+ parsing into `Group`/`Mesh`/`Bone` hierarchy with triangulated geometry, normals, UV sets, vertex colors, material indices, `MeshStandardMaterial` parameters, texture file metadata, transforms, and translation/rotation/scale animation clips from animation stacks |
| `THREE.ColladaLoader` | `ColladaLoader` | `ThreeLoaders` | done | XML `.dae` parsing with `XMLParser` for triangles, polylists, and polygons, positions/normals/UVs/colors, `profile_COMMON` materials and effects, scene node transforms, up-axis rotation, and unit scaling; animations, skinning, cameras, lights, and texture image decoding are not composed |
| `ColladaLoader` result | `ColladaResult` | `ThreeLoaders` | done | Carries the composed scene group, animation clips, kinematics dictionary, and parsed library identifiers |
| `THREE.USDLoader` | `USDLoader` | `ThreeLoaders` | done | Parses ASCII USDA layers directly and USDZ packages through `ThreeCodecs` ZIP, composing mesh prims, points/face indices, normals, `primvars:st` UVs, display colors, inherited `material:binding` with `UsdPreviewSurface` materials, xform ops, meters-per-unit scaling, and Z-up conversion; embedded USDZ textures decode synchronously |
| `THREE.USDZLoader` | `USDZLoader` | `ThreeLoaders` | done | Deprecated  alias subclass of `USDLoader` with the same behavior |
| `THREE.TDSLoader` | `TDSLoader` | `ThreeLoaders` | done | 3DS binary chunk parsing for named objects, triangle meshes, UVs, local matrices, face material groups, `MeshPhongMaterial` colors/specular/shininess/transparency, and texture map references |
| `THREE.KTX2Loader` | `KTX2Loader` | `ThreeLoaders` | done | Parses KTX2 containers through `ThreeCodecs`, returns `CompressedTexture` mipmaps for uncompressed RGBA8/RGB8/RG8/R8/BGRA8 and 32-bit float formats, supports cubemaps and `loadMipmaps`, and reports typed `KTX2LoaderError` failures for Basis supercompression, unsupported formats, and layouts |
| `KTX2Loader` errors | `KTX2LoaderError` | `ThreeLoaders` | done | Typed `Sendable` errors for invalid containers, unsupported supercompression, Basis transcoding, unsupported Vulkan formats, unsupported layouts, and missing loaded textures |
| `THREE.DRACOLoader` | `DRACOLoader` | `ThreeLoaders` | done | Matches decoder path/config/worker-limit/preload/dispose configuration; parsing and loading report `DRACOLoaderError.decoderUnavailable` until a Draco decoder is present in `ThreeCodecs` |
| `DRACOLoader` errors | `DRACOLoaderError` | `ThreeLoaders` | done | Typed `Sendable` errors for unavailable Draco decoding and invalid buffers |
| `MeshoptDecoder` | `MeshoptDecoder` | `ThreeLoaders` | done | Native Swift meshoptimizer decoder for vertex, index, sequence, glTF buffers, version checks, and octahedral/quaternion/exponential/color filters |
| `MeshoptDecoder` errors | `MeshoptDecoderError` | `ThreeLoaders` | done | Typed `Sendable` errors for unsupported modes and malformed meshopt buffers |
| `GLTFLoader~GLTFParser` | `GLTFParser` | `ThreeLoaders` | done | Exposes the raw glTF JSON document on `GLTF.parser`; internal caches and decoders build the scene objects |
| `THREE.EXRLoader` | `EXRLoader` | `ThreeLoaders` | done | Scanline OpenEXR header and channel parsing with uncompressed, RLE, ZIPS, and ZIP blocks decoded to half-float or float `DataTexture`; PIZ and other compression modes throw `LoaderError` |
| `EXRLoader` metadata | `EXRHeader` | `ThreeLoaders` | done | Typed header metadata: channels, compression name, data/display windows, line order, pixel aspect ratio, version, and spec flags |
| `THREE.SVGLoader` | `SVGLoader` | `ThreeLoaders` | done | Extracts `ShapePath` paths, colors, styles, and transforms from `path`, `rect`, `polygon`, `polyline`, `circle`, `ellipse`, `line`, `g`, `defs`, `use`, and `style`; static `createShapes`, fill/stroke material, and stroke helpers; gradients and filters omitted |
| `SVGLoader` result | `SVGResult` | `ThreeLoaders` | done | Carries parsed paths and the raw XML text; a live DOM is not exposed |
| `SVGLoader` stroke style | `SVGLoader.StrokeStyle` | `ThreeLoaders` | done | Typed value carrying stroke color, width, line join, line cap, and miter limit |
| `THREE.ThreeMFLoader` | `ThreeMFLoader` | `ThreeLoaders` | done | Reads ZIP 3MF packages through `ThreeCodecs`, parses relationships and model XML, builds component build items, mesh groups, base/color materials, vertex colors, and texture 2D groups; beam lattices and extensions omitted |
| `THREE.AMFLoader` | `AMFLoader` | `ThreeLoaders` | done | XML and ZIP-compressed AMF with materials, colors, transparency, object names, multi-volume meshes, and unit scaling; constellations unsupported |
| `THREE.MD2Loader` | `MD2Loader` | `ThreeLoaders` | done | Quake II MD2 header, skin, texture coordinates, embedded normal table, frame morph position/normal targets, and frame `AnimationClip` |
| `THREE.PCDLoader` | `PCDLoader` | `ThreeLoaders` | done | ASCII, binary, and LZF binary-compressed point clouds with x/y/z, rgb, normals, intensity, and label attributes into `Points` |
| `THREE.VOXLoader` | `VOXLoader` | `ThreeLoaders` | done | MagicaVoxel header and `SIZE`, `XYZI`, `RGBA`, `nTRN`, `nGRP`, and `nSHP` chunks; node scene graph assembly; static greedy mesh and 3D occupancy texture builders |
| `VOXLoader` chunk | `VOXChunk` | `ThreeLoaders` | done | Value type with palette, grid size, and raw voxel record data; includes the default 256-color palette |
| `VOXLoader` result | `VOXResult` | `ThreeLoaders` | done | Carries parsed model chunks and an optional scene graph |
| `THREE.GCodeLoader` | `GCodeLoader` | `ThreeLoaders` | done | Linear `G0`/`G1` toolpaths as per-layer or merged `LineSegments` groups with extruded and travel materials, positioning and extrusion modes; arcs skipped |
| `THREE.LDrawLoader` | `LDrawLoader` | `ThreeLoaders` | done | LDraw line parsing with embedded and external parts through `FileLoader`, `0 !COLOUR` materials, BFC winding, building steps, faces, lines, conditional lines, and file-map remapping |
| `THREE.PVRLoader` | `PVRLoader` | `ThreeLoaders` | done | PVR v2 and v3 PVRTC RGB/RGBA 2-bpp and 4-bpp compressed texture parsing with mip levels and six-face cubemaps; PVRTC format constants in `ThreeCore` |
| `THREE.TTFLoader` | `TTFLoader` | `ThreeLoaders` | done | TrueType `glyf` outlines with simple and composite glyphs, cmap formats 4 and 12, name/post/head metrics, reversed-command option, and 1000-unit typeface scaling; CFF and collections rejected |
| `TTFLoader` result | `TTFFontData` | `ThreeLoaders` | done | Typeface value with per-character glyph metrics and outline strings, ascender/descender, bounding box, underline metrics, and decoded name records |
| `THREE.NodeLoader` | `NodeLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `THREE.NodeMaterialLoader` | `NodeMaterialLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `THREE.NodeObjectLoader` | `NodeObjectLoader` | `ThreeLoaders` | planned | Requires `ThreeNodes`; intentionally omitted rather than stubbed |
| `OBJExporter` | `OBJExporter` | `ThreeExporters` | done | Merged geometry OBJ output with vertices, normals, UVs, sRGB vertex colors, faces, objects, `usemtl` names, lines, and points |
| `STLExporter` | `STLExporter` | `ThreeExporters` | done | ASCII and little-endian binary STL output with computed facet normals; typed `STLExportResult` |
| `STLExporter` result | `STLExportResult` | `ThreeExporters` | done | `ascii(String)` / `binary(Data)` value enum replacing the JavaScript string-or-ArrayBuffer union |
| `PLYExporter` | `PLYExporter` | `ThreeExporters` | done | ASCII and binary big/little-endian PLY with positions, normals, UVs, sRGB colors, faces, points, exclusions, and custom property mapping; typed `PLYExportResult` |
| `PLYExporter` result | `PLYExportResult` | `ThreeExporters` | done | `ascii(String)` / `binary(Data)` value enum replacing the JavaScript string-or-ArrayBuffer union |
| `GLTFExporter` | `GLTFExporter` | `ThreeExporters` | done | glTF 2.0 JSON and GLB export: scenes, nodes, meshes, accessors, buffer views, materials, PNG/JPEG/WebP images, `KHR_texture_transform`, `EXT_texture_webp`, cameras, `KHR_lights_punctual`, skins with inverse bind matrices, morph targets with weights and target names, multiple animation clips including weights and bone tracks, `KHR_materials_unlit`, `KHR_materials_emissive_strength`, `KHR_materials_clearcoat`, and `KHR_materials_transmission` |
| `KTX2Exporter` | `KTX2Exporter` | `ThreeExporters` | done | Single-level KTX2 containers for `DataTexture` and `Data3DTexture` in RGBA/RG/RED formats with unsigned-byte, half-float, and float data |
| `USDZExporter` | `USDZExporter` | `ThreeExporters` | done | USDA scene serialization with transform ops, meshes with normals/UVs/display colors, `UsdPreviewSurface` materials with embedded PNG/JPEG textures, cameras, basic UsdLux lights, animation time samples, AR anchoring, and 64-byte aligned stored USDZ packaging |
| `USDZExporter~Options` | `USDZExporter.Options`, `USDZExporter.AR` | `ThreeExporters` | done | Texture size, visibility, AR anchoring, Quick Look texture compatibility, animation clips and frame rate; typed nested anchoring settings |
| `USDZExporter~OnDone` / `OnError` | `parse` closure overloads, `parseAsync(_:_:)` | `ThreeExporters` | done | Callbacks run synchronously on the main actor; `parseAsync` returns archive `Data` |
| `USDZExporter` texture utils | `USDZTextureUtils` | `ThreeExporters` | done | Decompression hook for `CompressedTexture` inputs; assign through `setTextureUtils(_:)` |
| `USDZExporter` errors | `USDZExportError` | `ThreeExporters` | done | Typed errors for compressed textures without utils, invalid image data, unsupported image sources, encoding failures, and archive size limits |
| `EXRExporter` | `EXRExporter` | `ThreeExporters` | done | Scanline OpenEXR writer from `FloatType`/`HalfFloatType` RGBA `DataTexture` inputs with `FloatType`/`HalfFloatType` output, vertical flip, and NONE/RLE/ZIPS/ZIP compression |
| `EXRExporter~Options` | `EXRExporter.Options`, `EXRCompression`, `NO_COMPRESSION`, `RLE_COMPRESSION`, `ZIPS_COMPRESSION`, `ZIP_COMPRESSION`, `PIZ_COMPRESSION` | `ThreeExporters` | done | Output type, compression method, and texture index; compatibility constants keep the  names |
| `EXRExporter` errors | `EXRExportError` | `ThreeExporters` | done | Typed errors for unsupported inputs, texture type/format mismatches, invalid data and dimensions, unsupported output types, and PIZ requests |
| `DRACOExporter` | `DRACOExporter` | `ThreeExporters` | planned | Requires a pure-Swift Draco geometry encoder (Edgebreaker or sequential mesh and point cloud coding with attribute quantization); intentionally omitted rather than shipping a stub that cannot produce valid `.drc` buffers |
| `THREE.Controls` | `Controls` | `ThreeCore` | done | Base class over platform-neutral pointer elements |
| Controls pointer input | `ControlsPointerEvent` | `ThreeControls` | done | Sendable pointer value with pointer id, type, positions, button, buttons, modifiers, and movement deltas |
| Pointer kind values | `ControlsPointerType` | `ThreeControls` | done | `.mouse`, `.pen`, `.touch` |
| Controls wheel input | `ControlsWheelEvent` | `ThreeControls` | done | Sendable wheel value with position, deltas, mode, and modifiers |
| Wheel delta units | `ControlsWheelDeltaMode` | `ThreeControls` | done | `.pixel`, `.line`, `.page` |
| Controls key input | `ControlsKeyEvent` | `ThreeControls` | done | Sendable key value with key, code, and modifiers |
| Controls viewport rectangle | `ControlsRect` | `ThreeControls` | done | `left`, `top`, `width`, `height`; shared by hosts and control handlers |
| Controls DOM adapter | `ControlsHost` | `ThreeControls` | done | Supplies viewport bounds, cursor style, pointer capture, and pointer lock requests |
| Mouse action values | `ControlsMouseAction` | `ThreeControls` | done | `.rotate`, `.dolly`, `.pan` raw values for `Controls.MouseButtons` |
| Touch action values | `ControlsTouchAction` | `ThreeControls` | done | `.rotate`, `.pan`, `.dollyPan`, `.dollyRotate` raw values for `Controls.TouchButtons` |
| Arcball mouse bindings | `ArcballMouseAction` | `ThreeControls` | done | `operation` (`PAN`/`ROTATE`/`ZOOM`/`FOV`), `mouse` button or `"WHEEL"` string, and optional `CTRL`/`SHIFT` modifier |
| Abort support | `AbortController` | `ThreeCore` | done | Loader request cancellation controller |
| Abort support | `AbortSignal` | `ThreeCore` | done | Cancellation signal with `aborted` state |
| `TypedArray` storage | `TypedArray` | `ThreeCore` | done | Typed numeric array view over shared bytes |
| `ArrayBuffer` storage | `TypedArrayBuffer` | `ThreeCore` | done | Sendable shared byte buffer with mutex protection |
| `THREE.StaticDrawUsage` etc. | `Usage` | `ThreeCore` | done | Enum plus top-level compatibility constants |
| `attribute.updateRanges` entries | `UpdateRange` | `ThreeCore` | done | `start`/`count` value type |
| `Uniform` cloneable values | `UniformValue` | `ThreeCore` | done | Protocol for cloning uniform payloads |
| Texture filters | `TextureFilter` | `ThreeCore` | done | Shared render-target/file filter enum plus top-level constants |
| Texture wrapping | `TextureWrapping` | `ThreeCore` | done | Shared wrapping enum plus top-level constants |
| Texture formats | `TextureFormat` | `ThreeCore` | done | Shared pixel format enum plus top-level constants |
| Texture data types | `TextureDataType` | `ThreeCore` | done | Shared component type enum plus top-level constants |
| Texture mappings | `TextureMapping` | `ThreeCore` | done | Shared mapping enum plus top-level constants |
| `THREE.Event` payload | `Event` | `ThreeCore` | done | Event type, target, details dictionary, typed accessors |
| Event listener token | `EventListener` | `ThreeCore` | done | Callable listener wrapper used for identity and removal |
| `THREE.InstancedBufferGeometry` | `InstancedBufferGeometry` | `ThreeGeometries` | done | `instanceCount` defaults to infinity; `isInstancedBufferGeometry` |
| Geometry attribute dictionary values | `GeometryAttribute` | `ThreeGeometries` | done | `@MainActor` protocol conformed by `BufferAttribute` and `InterleavedBufferAttribute` |
| `BufferGeometry.groups` entries | `GeometryGroup` | `ThreeGeometries` | done | `start`, `count`, `materialIndex` value type |
| `BufferGeometry.drawRange` | `DrawRange` | `ThreeGeometries` | done | `start` is `Int`; `count` is `Float` with default infinity |
| BufferGeometry raycast face | `BufferGeometry.Face` | `ThreeGeometries` | done | Sendable `RaycastFace` payload with vertex indices, normal, material index |
| `THREE.CapsuleGeometry` | `CapsuleGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isCapsuleGeometry` |
| `THREE.CircleGeometry` | `CircleGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isCircleGeometry` |
| `THREE.ConeGeometry` | `ConeGeometry` | `ThreeGeometries` | done | Extends `CylinderGeometry`; `isConeGeometry` |
| `THREE.CylinderGeometry` | `CylinderGeometry` | `ThreeGeometries` | done | Torso and cap groups, typed `Parameters`, `isCylinderGeometry` |
| `THREE.DodecahedronGeometry` | `DodecahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isDodecahedronGeometry` |
| `THREE.EdgesGeometry` | `EdgesGeometry` | `ThreeGeometries` | done | Threshold angle edge extraction, `isEdgesGeometry` |
| `THREE.IcosahedronGeometry` | `IcosahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isIcosahedronGeometry` |
| `THREE.OctahedronGeometry` | `OctahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isOctahedronGeometry` |
| `THREE.PlaneGeometry` | `PlaneGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isPlaneGeometry` |
| `THREE.PolyhedronGeometry` | `PolyhedronGeometry` | `ThreeGeometries` | done | Subdivision and UV seam correction, `isPolyhedronGeometry` |
| `THREE.RingGeometry` | `RingGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isRingGeometry` |
| `THREE.SphereGeometry` | `SphereGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isSphereGeometry` |
| `THREE.TetrahedronGeometry` | `TetrahedronGeometry` | `ThreeGeometries` | done | Extends `PolyhedronGeometry`; `isTetrahedronGeometry` |
| `THREE.TorusGeometry` | `TorusGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isTorusGeometry` |
| `THREE.TorusKnotGeometry` | `TorusKnotGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isTorusKnotGeometry` |
| `THREE.WireframeGeometry` | `WireframeGeometry` | `ThreeGeometries` | done | Deduplicated edges, `isWireframeGeometry` |
| `THREE.ExtrudeGeometry` | `ExtrudeGeometry` | `ThreeGeometries` | done | Typed `Parameters`/`Options`, bevels, steps, depth, `extrudePath`, `WorldUVGenerator`; `isExtrudeGeometry` |
| `THREE.LatheGeometry` | `LatheGeometry` | `ThreeGeometries` | done | Positional init, typed `Parameters`, `isLatheGeometry` |
| `THREE.ShapeGeometry` | `ShapeGeometry` | `ThreeGeometries` | done | Single shape or array groups, typed `Parameters`, `isShapeGeometry` |
| `THREE.TubeGeometry` | `TubeGeometry` | `ThreeGeometries` | done | `Curve<Vector3>` path, Frenet frames, typed `Parameters`, `isTubeGeometry` |
| `THREE.ShapeUtils` | `ShapeUtils` | `ThreeGeometries` | done | `area`, `isClockWise`, `removeDupEndPts`, `addContour`, `triangulateShape` |
| `THREE.Earcut` | `Earcut` | `ThreeGeometries` | done | Static `triangulate(_:_:_:)` pure-Swift ear clipping |
| `ExtrudeGeometry~Options` / `WorldUVGenerator` | `ExtrudeGeometry.Options`, `ExtrudeGeometry.UVGenerator`, `WorldUVGenerator` | `ThreeGeometries` | done | Typed options struct, UV generator protocol, and world-space UV generator |
| `THREE.Curve` | `Curve<Point: CurvePoint>` | `ThreeCurves` | done | `@MainActor` generic base; `Point` is `Vector2` or `Vector3`; `computeFrenetFrames` is available on `Curve<Vector3>` |
| Curve return point type | `CurvePoint` | `ThreeCurves` | done | Protocol requiring point ops; `Vector2` and `Vector3` conform |
| `Curve#computeFrenetFrames` result object | `FrenetFrames` | `ThreeCurves` | done | Sendable struct with `tangents`, `normals`, and `binormals` arrays |
| `THREE.CurvePath` | `CurvePath<Point: CurvePoint>` | `ThreeCurves` | done | `@MainActor` class; `add`, `closePath`, `getPoint`, `getLength`, `getCurveLengths`, `updateArcLengths`, `getPoints`, `getSpacedPoints`, `toJSON`/`fromJSON` |
| `THREE.Path` | `Path` | `ThreeCurves` | done | `CurvePath<Vector2>` subclass; Canvas-style path commands, arcs, ellipses, splines, `currentPoint` |
| `THREE.Shape` | `Shape` | `ThreeCurves` | done | `Path` subclass with `uuid`, `holes`, `getPointsHoles`, and nested `Shape.ExtractPoints` |
| `THREE.ShapePath` | `ShapePath` | `ThreeCurves` | done | Holds `Color`, `subPaths`, `currentPath`, `userData`, and converts paths to shapes with nonzero/evenodd fill rules via `userData.style.fillRule` |
| `THREE.Interpolations`, `CatmullRom`, `QuadraticBezier`, `CubicBezier` | `Interpolations` | `ThreeCurves` | done | Static spline and Bezier functions |
| `THREE.Curves` namespace | `Curves` | `ThreeCurves` | done | Nested type aliases for all built-in curve classes; internal type-name registry used by `CurvePath.fromJSON` |
| `THREE.ArcCurve` | `ArcCurve` | `ThreeCurves` | done | `EllipseCurve` subclass with `isArcCurve` |
| `THREE.CatmullRomCurve3` | `CatmullRomCurve3` | `ThreeCurves` | done | `closed`, `tension`, and `CurveType` enum (`centripetal`, `chordal`, `catmullrom`) |
| `THREE.CubicBezierCurve` | `CubicBezierCurve` | `ThreeCurves` | done | 2D cubic Bezier with `v0`...`v3` |
| `THREE.CubicBezierCurve3` | `CubicBezierCurve3` | `ThreeCurves` | done | 3D cubic Bezier with `v0`...`v3` |
| `THREE.EllipseCurve` | `EllipseCurve` | `ThreeCurves` | done | Center, radii, angles, clockwise flag, and rotation |
| `THREE.LineCurve` | `LineCurve` | `ThreeCurves` | done | 2D line segment with direct tangent methods |
| `THREE.LineCurve3` | `LineCurve3` | `ThreeCurves` | done | 3D line segment with direct tangent methods |
| `THREE.QuadraticBezierCurve` | `QuadraticBezierCurve` | `ThreeCurves` | done | 2D quadratic Bezier with `v0`...`v2` |
| `THREE.QuadraticBezierCurve3` | `QuadraticBezierCurve3` | `ThreeCurves` | done | 3D quadratic Bezier with `v0`...`v2` |
| `THREE.SplineCurve` | `SplineCurve` | `ThreeCurves` | done | 2D Catmull-Rom spline through a point list |
| `THREE.Node` | `Node` | `ThreeNodes` | done | `@MainActor` base graph node with IDs, version/cache keys, traversal, update callbacks, build/generate; `NodeUpdateType`, `NodeShaderStage`, `NodeAccess`, `NodeType`, and `NodeBuildStage` constants exposed as Swift enums/namespaces |
| `THREE.NodeBuilder` | `NodeBuilder` | `ThreeNodes` | done | MSL code generator for vertex/fragment entry points, uniform struct layout and packing, varying/attribute bindings, texture/sampler declarations, user functions, conditionals, loops, structs, and diagnostics; `NodeShaderProgram`, `NodeUniformLayout`, `NodeUniformField`, `NodeUniformBinding`, `NodeTextureBinding`, `NodeBuiltinUniforms` describe generated programs |
| `THREE.NodeFrame`, `THREE.NodeCache`, `THREE.NodeCode`, `THREE.NodeError` | `NodeFrame`, `NodeCache`, `NodeCode`, `NodeError` | `ThreeNodes` | done | Frame update scheduling, per-build node data cache, native code entries, and typed build diagnostic errors |
| `THREE.NodeUniform`, `THREE.NodeVar`, `THREE.NodeVarying`, `THREE.NodeAttribute` | `NodeUniform`, `NodeVar`, `NodeVarying`, `NodeAttribute` | `ThreeNodes` | done | Value descriptors for generated uniform, variable, varying, and attribute metadata |
| `THREE.NodeFunction`, `THREE.NodeFunctionInput`, `THREE.NodeParser` | `NodeFunction`, `NodeFunctionInput`, `NodeParser` | `ThreeNodes` | done | Native function base, input descriptors, and parser base hook; concrete `GLSLNodeParser`/`GLSLNodeFunction` remain planned |
| `THREE.StructType`, `THREE.StructTypeNode`, `THREE.StructNode`, `THREE.OutputStructNode` | `StructType`, `StructTypeNode`, `StructNode`, `OutputStructNode` | `ThreeNodes` | done | Structure member declarations, structure value construction via declared variables, and output structure emission |
| `THREE.TempNode` | `TempNode` | `ThreeNodes` | done | Base node for default-value nodes |
| `THREE.ConstNode` | `ConstNode` | `ThreeNodes` | done | Constant literals; additive typed convenience nodes `FloatNode`, `IntNode`, `UIntNode`, `BoolNode`, `ColorNode`, `Matrix3Node`, `Matrix4Node` |
| `THREE.ColorNode`, vector nodes | `ColorNode`, `Vector2Node`, `Vector3Node`, `Vector4Node` | `ThreeNodes` | done | Swift value constructors for color and float vectors with component-node support; additive names over Three.js value types |
| `THREE.UniformNode`, `THREE.UniformGroupNode` | `UniformNode`, `UniformGroupNode`, `UniformGroups` | `ThreeNodes` | done | Value-backed uniforms updated by `setValue`; groups `frameGroup()`, `renderGroup()`, `objectGroup()`, `uniformGroup(_:order:updateType:)`, `sharedUniformGroup(_:order:updateType:)` |
| `THREE.VarNode` | `VarNode` | `ThreeNodes` | done | Mutable/read-only declarations via `toVar(_:)`/`toConst(_:)`; variables are declared once per stage |
| `THREE.AssignNode` | `AssignNode` | `ThreeNodes` | done | Assignment statements and `assign`, `addAssign`, `subAssign`, `mulAssign`, `divAssign`, `modAssign` methods |
| `THREE.InputNode` | `InputNode` | `ThreeNodes` | done | Base input value node with inferred type and precision metadata |
| `THREE.AttributeNode`, `THREE.VertexColorNode` | `AttributeNode`, `VertexColorNode` | `ThreeNodes` | done | Vertex attributes for `position`, `normal`, `uv`, and `color` with vertex/fragment stage mapping; unsupported attribute names report diagnostics |
| `THREE.PropertyNode`, `THREE.ParameterNode` | `PropertyNode`, `ParameterNode` | `ThreeNodes` | done | Named shared shader properties and function parameter placeholders |
| `THREE.VaryingNode` | `VaryingNode` | `ThreeNodes` | done | Custom interpolated varyings; fixed position/normal/UV/color varyings are generated for all node materials |
| `THREE.StackNode`, `THREE.ContextNode`, `THREE.SubBuildNode` | `StackNode`, `ContextNode`, `SubBuildNode` | `ThreeNodes` | done | Ordered statement lists and context/sub-build passthrough nodes |
| `THREE.BypassNode` | `BypassNode` | `ThreeNodes` | done | Side-effect node evaluated before a value node |
| `THREE.ConvertNode` | `ConvertNode` | `ThreeNodes` | done | Type conversion with overload matching; `convert(_:_:)` and `toFloat`/`toInt`/`toUint`/`toBool`/`toVec2`/`toVec3`/`toVec4`/`toColor` methods |
| `THREE.OperatorNode` | `OperatorNode` | `ThreeNodes` | done | Arithmetic, comparison, logical, and bitwise operators with vector/matrix type promotion; chainable Swift methods |
| `THREE.MathNode` | `MathNode` | `ThreeNodes` | done | Shader math functions including trig, exp/log, sqrt, normalize/length/dot/cross/distance, mix/clamp/saturate, step/smoothstep, reflect/refract, matrix helpers, and derivatives; free functions and Node methods |
| `THREE.ConditionalNode` | `ConditionalNode` | `ThreeNodes` | done | `select`/`cond` ternary conditions and `.select`; `ConditionalNode` emits MSL ternary expressions |
| `THREE.SplitNode`, `THREE.MemberNode` | `SplitNode`, `MemberNode` | `ThreeNodes` | done | Swizzle extraction (`.xyz`, `.rgb`, `.x` properties and `split(_:)`) and structure member access (`get(_:)`) |
| `THREE.LoopNode`, `THREE.IfNode`, `THREE.ExpressionNode`, `THREE.DiscardNode` | `LoopNode`, `IfNode`, `ExpressionNode`, `DiscardNode` | `ThreeNodes` | done | Statement loops/ifs for functions, raw expressions, and fragment discard |
| `THREE.CodeNode`, `THREE.FunctionNode`, `THREE.FunctionCallNode` | `CodeNode`, `FunctionNode`, `FunctionCallNode` | `ThreeNodes` | done | Node-graph user functions (`Fn`), native MSL function templates, function calls with uniform/texture/context parameters, and code nodes |
| `THREE.TextureNode` | `TextureNode` | `ThreeNodes` | done | 2D texture sampling declares texture/sampler bindings and returns vec4 samples; level/bias/grad/compare/cube/3D variants planned |
| `THREE.UVNode`, `THREE.PositionNode`, `THREE.NormalNode`, `THREE.CameraNode`, `THREE.ModelNode`, `THREE.FrontFacingNode` | `UVNode`, `PositionNode`, `NormalNode`, `CameraNode`, `ModelNode`, `FrontFacingNode` | `ThreeNodes` | done | TSL accessors for UV, local/world/view position and normal, camera position/matrices, model matrices/position/direction/scale, and fragment facing |
| `THREE.TSL` | `TSL` | `ThreeNodes` | done | Free function surface (`float`, `int`, `uint`, `bool`, `vec2/3/4`, `ivec`/`uvec`, `mat2/3/4`, `color`, `uniform`, `attribute`, `uv`, position/normal/camera/model accessors, `texture`, `sampler`, `varying`, `property`, `convert`, `split`, `select`, `cond`, `Fn`, `If`, `Loop`, math functions), Node methods, swizzle properties, and `TSL` constants |
| `NodeMaterial`, `MeshBasicNodeMaterial` | `NodeMaterial`, `MeshBasicNodeMaterial` | `ThreeNodes` | done | Unlit node material with `colorNode`, `opacityNode`, `positionNode`, `vertexNode`, `fragmentNode`, `alphaTest`, alpha testing, map/vertex-color defaults, and `MetalRenderer` integration; `normalNode` is stored for future lit materials |
| Swizzle property surface | `.x`, `.y`, `.z`, `.w`, `.r`, `.g`, `.b`, `.a`, `.xy`, `.xz`, `.yz`, `.xyz`, `.rgb`, `.rgba`, `.st`, `split(_:)` | `ThreeNodes` | done | Swift properties replace the JavaScript prototype swizzle getters; arbitrary swizzles use `split(_:)` |
| Remaining node materials (`MeshStandardNodeMaterial`, `MeshPhysicalNodeMaterial`, `MeshLambertNodeMaterial`, `MeshPhongNodeMaterial`, `MeshToonNodeMaterial`, `MeshMatcapNodeMaterial`, `MeshNormalNodeMaterial`, `PointsNodeMaterial`, `LineBasicNodeMaterial`, `LineDashedNodeMaterial`, `SpriteNodeMaterial`, `ShadowNodeMaterial`, `VolumeNodeMaterial`, `Line2NodeMaterial`, `MeshSSSNodeMaterial`, `NodeMaterialInstance`) | — | `ThreeNodes` | planned | Standard/physical/lambert/phong/toon/matcap/normal/points/line/dashed/sprite/shadow/volume/line2/SSS node materials are not implemented yet |
| `src/nodes/math` remaining classes (`BitcastNode`, `BitcountNode`, `Hash`, `PackFloatNode`, `Packed4x8IntegerNode`, `UnpackFloatNode`, `TriNoise3D`, node `MathUtils`) | — | `ThreeNodes` | planned | Bit manipulation, hashing, packing, and noise nodes are not implemented yet |
| `src/nodes/accessors` remaining classes (`Arrays`, `BufferAttributeNode`, `BufferNode`, `BuiltinNode`, `ClippingNode`, `CubeTextureNode`, `Instance`, `Lights`, `MaterialNode`, `MaterialProperties`, `MaterialReferenceNode`, `ModelViewProjectionNode`, `Morph`, `Object3DNode`, `PointUVNode`, `ReferenceAttributeNode`, `ReferenceBaseNode`, `ReferenceElementNode`, `ReferenceNode`, `RendererReferenceNode`, `SceneProperties`, `Skinning`, `StorageBufferNode`, `StorageTexture3DNode`, `StorageTextureNode`, `Tangent`, `TangentUtils`, `Texture3DNode`, `TextureBicubic`, `TextureSizeNode`, `UniformArrayNode`, `UserDataNode`, `VelocityNode`) | — | `ThreeNodes` | planned | Storage buffers, arrays, skinning/morph/clipping/instancing/tangent/bitangent/cube/3D texture and reference/material accessors are not implemented yet |
| `src/nodes/display` remaining classes (`BlendModes`, `BumpMapNode`, `ColorAdjustment`, `ColorSpaceFunctions`, `ColorSpaceNode`, `NormalMapNode`, `PassNode`, `PremultiplyAlphaFunctions`, `RenderOutputNode`, `ScreenNode`, `ToneMappingFunctions`, `ToneMappingNode`, `ToonOutlinePassNode`, `ViewportDepthNode`, `ViewportDepthTextureNode`, `ViewportSharedTextureNode`, `ViewportTextureNode`) | — | `ThreeNodes` | planned | Display/post-processing, color-space, tone-mapping, normal/bump map, and viewport nodes are not implemented yet |
| `src/nodes/utils` remaining classes (`ArrayElementNode`, `CubeMapNode`, `DebugNode`, `EquirectUV`, `EventNode`, `FlipNode`, `FunctionOverloadingNode`, `JoinNode`, `MatcapUV`, `MaxMipLevelNode`, `Oscillators`, `Packing`, `PostProcessingUtils`, `RTTNode`, `ReflectorNode`, `Remap`, `RotateNode`, `SampleNode`, `SetNode`, `SpriteSheetUV`, `SpriteUtils`, `StorageArrayElementNode`, `Timer`, `TriplanarTextures`, `UVUtils`, `ViewportUtils`) | — | `ThreeNodes` | planned | Utility nodes for packing, remapping, rotating, sprites, textures, timers, RTT, reflectors, and event/debug helpers are not implemented yet |
| `src/nodes/lighting`, `src/nodes/functions` lighting models (`AONode`, `AmbientLightNode`, `AnalyticLightNode`, `BasicEnvironmentNode`, `BasicLightMapNode`, `DirectionalLightNode`, `EnvironmentNode`, `HemisphereLightNode`, `IESSpotLightNode`, `IrradianceNode`, `LightProbeNode`, `LightUtils`, `LightingContextNode`, `LightingNode`, `LightsNode`, `PointLightNode`, `PointShadowNode`, `ProjectorLightNode`, `RectAreaLightNode`, `ShadowBaseNode`, `ShadowFilterNode`, `ShadowNode`, `SpotLightNode`, `BasicLightingModel`, `PhongLightingModel`, `PhysicalLightingModel`, `ShadowMaskModel`, `ToonLightingModel`, `VolumetricLightingModel`, BSDF functions, `getAlphaHashThreshold`, `getGeometryRoughness`, `getParallaxCorrectNormal`, `getRoughness`, `getShIrradianceAt`) | — | `ThreeNodes` | planned | Lighting node models, shadow nodes, and BSDF functions are not wired to `NodeMaterial` yet; node materials currently render unlit |
| `src/nodes/gpgpu`, `src/nodes/materialx`, `src/nodes/pmrem`, `src/nodes/procedural`, `src/nodes/shapes`, `src/nodes/fog`, `src/nodes/geometry`, `src/nodes/core` remaining classes (`ArrayNode`, `IndexNode`, `IsolateNode`, `LightingModel`, `MRTNode`, `OverrideContextNode`, `InspectorNode`, `StackTrace`, `AtomicFunctionNode`, `BarrierNode`, `ComputeBuiltinNode`, `ComputeNode`, `SubgroupFunctionNode`, `WorkgroupInfoNode`, `PMREMNode`, `PMREMUtils`, `Checker`, `Shapes`, `Fog`, `RangeNode`, MaterialX nodes) | — | `ThreeNodes` | planned | Compute, storage, MRT, fog, shape, range, procedural, PMREM, and MaterialX node systems are not implemented yet |
| `src/nodes/parsers` (`GLSLNodeParser`, `GLSLNodeFunction`) | — | `ThreeNodes` | planned | Node function parsers for GLSL source remain planned; `NodeParser` base and native MSL function templates are available |
| `NodeLoader`, `NodeMaterialLoader`, `NodeObjectLoader` | — | `ThreeLoaders` | planned | Loader support for node graphs and node materials is planned with `ThreeNodes` |

| `THREE.CullFaceNone`, `CullFaceBack`, `CullFaceFront`, `CullFaceFrontBack` | `CullFace`, compatibility constants | `ThreeMaterials` | done | Face culling constants matching Three.js raw values |
| `THREE.MOUSE`, `THREE.TOUCH` | `MOUSE`, `TOUCH` | `ThreeCore` | done | Mouse button/action and touch action constants matching Three.js raw values |

| CurveExtras (`examples/jsm/curves/CurveExtras.js`) | `CinquefoilKnot`, `DecoratedTorusKnot4a`, `DecoratedTorusKnot4b`, `DecoratedTorusKnot5a`, `DecoratedTorusKnot5c`, `FigureEightPolynomialKnot`, `GrannyKnot`, `HeartCurve`, `HelixCurve`, `KnotCurve`, `TorusKnot`, `TrefoilKnot`, `TrefoilPolynomialKnot`, `VivianiCurve` | `ThreeCurves` | done | 14 parametric knot and heart curves matching Three.js formulas and default scales |

| `ImprovedNoise`, `Capsule`, `Lut`, `ColorMapKeywords`, `ColorMapStop` | `ImprovedNoise`, `Capsule`, `Lut`, `ColorMapKeywords`, `ColorMapStop` | `ThreeMath` | done | Perlin improved noise, capsule geometry/box intersection helpers, and color lookup tables with built-in and custom color maps |

| `BoxLineGeometry`, `ParametricGeometry`, `AnimationClipCreator`, `RectAreaLightHelper` | `BoxLineGeometry`, `ParametricGeometry`, `AnimationClipCreator`, `RectAreaLightHelper` | `ThreeGeometries` / `ThreeAnimation` / `ThreeHelpers` | done | Box wireframe geometry, parametric surface geometry (closure returns `Vector3`), procedural clip factory, and rectangular area light helper |

| `SPLATLoader`, `GaussianSplatUtils` | `SPLATLoader`, `GaussianSplatUtils` | `ThreeLoaders` | done | Fixed-width `.splat` Gaussian splat decoding and shared covariance, color, and spherical harmonics helpers |

| `VertexNormalsHelper`, `VertexTangentsHelper` | `VertexNormalsHelper`, `VertexTangentsHelper` | `ThreeHelpers` | done | Per-vertex normal and tangent line helpers with geometry transform updates and dispose |

| `MeshSurfaceSampler` | `MeshSurfaceSampler` | `ThreeObjects` | done | Weighted mesh surface sampling with deterministic random generators and normal/color/UV interpolation |

| `BasicShader`, `BrightnessContrastShader`, `HueSaturationShader`, `KaleidoShader`, `LuminosityShader`, `SepiaShader` | `BasicShader`, `BrightnessContrastShader`, `HueSaturationShader`, `KaleidoShader`, `LuminosityShader`, `SepiaShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for basic, brightness/contrast, hue/saturation, kaleido, luminosity, and sepia effects |

| `BleachBypassShader`, `BlendShader`, `ColorifyShader`, `ExposureShader`, `MirrorShader`, `HorizontalBlurShader`, `VerticalBlurShader`, `UnpackDepthRGBAShader` | `BleachBypassShader`, `BlendShader`, `ColorifyShader`, `ExposureShader`, `MirrorShader`, `HorizontalBlurShader`, `VerticalBlurShader`, `UnpackDepthRGBAShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for bleach bypass, blend, colorify, exposure, mirror, separable blur, and depth unpack effects |

| `ACESFilmicToneMappingShader`, `DOFMipMapShader`, `DigitalGlitch`, `NormalMapShader`, `TriangleBlurShader`, `WaterRefractionShader` | `ACESFilmicToneMappingShader`, `DOFMipMapShader`, `DigitalGlitch`, `NormalMapShader`, `TriangleBlurShader`, `WaterRefractionShader` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for ACES tone mapping, DOF mipmaps, digital glitch, tangent normal maps, triangle blur, and water refraction effects |

| Objective-C compatibility | `TSWObject3D`, `TSWScene`, `TSWPerspectiveCamera`, `TSWGeometry`, `TSWBoxGeometry`, `TSWSphereGeometry`, `TSWMaterial`, `TSWMeshStandardMaterial`, `TSWMeshBasicMaterial`, `TSWMesh`, `TSWAmbientLight`, `TSWDirectionalLight`, `TSWPointLight`, `TSWMetalHost`, `TSWOffscreenRenderer` | `ThreeObjC` | done | `@objc` facade over scenes, nodes, perspective camera, geometries, materials, lights, live Metal host, and offscreen PNG renderer; runnable Objective-C example in `Examples/ObjectiveC` |

| `FocusShader`, `FreiChenShader`, `DepthLimitedBlurShader`, `BlurShaderUtils` | `FocusShader`, `FreiChenShader`, `DepthLimitedBlurShader`, `BlurShaderUtils` | `ThreePostprocessing` | done | Shader definitions and `ShaderPass.Shader` presets for focus blur, Frei-Chen edges, and depth-limited blur, plus Gaussian kernel sampling helpers |

| `PackedSphericalHarmonicsBand` | `PackedSphericalHarmonicsBand` | `ThreeLoaders` | done | Packed uint32 spherical harmonics band value with byte view |

| `SortUtils`, `CameraUtils` | `SortUtils`, `CameraUtils` | `ThreeCore`, `ThreeObjects` | done | Stable radix sorting for unsigned 32-bit keys; perspective camera corner framing |

| `GeometryUtils` | `GeometryUtils` | `ThreeGeometries` | done | Hilbert 2D/3D curves and Gosper island generator |

| `FlakesTexture` | `FlakesTexture` | `ThreeTextures` | done | Random flake normal-map image generator on `CGContextCanvas` |

| `ParametricFunctions` | `ParametricFunctions` | `ThreeGeometries` | done | Klein bottle, plane, Möbius strip, and volumetric Möbius strip functions |

| `LUTCubeLoader`, `LUT3dlLoader`, `LUTCubeResult`, `LUT3dlResult` | `LUTCubeLoader`, `LUT3dlLoader` | `ThreeLoaders` | done | Cube and 3DL LUT parsers with 3D data textures and typed results |
| `TSWAfterimagePass` | `TSWAfterimagePass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnimationAction` | `TSWAnimationAction` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnimationClip` | `TSWAnimationClip` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnimationMixer` | `TSWAnimationMixer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWArcCurve` | `TSWArcCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWArcballControls` | `TSWArcballControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWArrowHelper` | `TSWArrowHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAudio` | `TSWAudio` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAudioAnalyser` | `TSWAudioAnalyser` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAudioListener` | `TSWAudioListener` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAxesHelper` | `TSWAxesHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBloomPass` | `TSWBloomPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBokehPass` | `TSWBokehPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBone` | `TSWBone` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBooleanKeyframeTrack` | `TSWBooleanKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBox3` | `TSWBox3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBox3Helper` | `TSWBox3Helper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBoxHelper` | `TSWBoxHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBoxLineGeometry` | `TSWBoxLineGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBufferAttribute` | `TSWBufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBufferGeometry` | `TSWBufferGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBufferGeometryUtils` | `TSWBufferGeometryUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEdgeSplitModifier` | `TSWEdgeSplitModifier` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineGeometry` | `TSWLineGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineSegmentsGeometry` | `TSWLineSegmentsGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTessellateModifier` | `TSWTessellateModifier` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWireframeGeometry2` | `TSWWireframeGeometry2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRollerCoasterGeometry` | `TSWRollerCoasterGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRollerCoasterLiftersGeometry` | `TSWRollerCoasterLiftersGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRollerCoasterShadowGeometry` | `TSWRollerCoasterShadowGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkyGeometry` | `TSWSkyGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTreesGeometry` | `TSWTreesGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGeometryCompressionUtils` | `TSWGeometryCompressionUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWIESLoader` | `TSWIESLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkeletonUtils` | `TSWSkeletonUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkeletonRetargetOptions` | `TSWSkeletonRetargetOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBVHLoader` | `TSWBVHLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBVHLoaderResult` | `TSWBVHLoaderResult` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTubePainter` | `TSWTubePainter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWToonShader1` | `TSWToonShader1` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWToonShader2` | `TSWToonShader2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWToonShaderHatching` | `TSWToonShaderHatching` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWToonShaderDotted` | `TSWToonShaderDotted` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSceneOptimizer` | `TSWSceneOptimizer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPoissonDenoiseShader` | `TSWPoissonDenoiseShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBokehDepthShader` | `TSWBokehDepthShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWParallaxBarrierEffect` | `TSWParallaxBarrierEffect` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnaglyphEffect` | `TSWAnaglyphEffect` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWKSPLATLoader` | `TSWKSPLATLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTileCreasedNormalsPlugin` | `TSWTileCreasedNormalsPlugin` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightProbeGridUtils` | `TSWLightProbeGridUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightProbeGridReplacement` | `TSWLightProbeGridReplacement` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorUtils` | `TSWColorUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSortUtils` | `TSWSortUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTeapotGeometry` | `TSWTeapotGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWReflector` | `TSWReflector` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWReflectorOptions` | `TSWReflectorOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRefractor` | `TSWRefractor` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRefractorOptions` | `TSWRefractorOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWater` | `TSWWater` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWaterOptions` | `TSWWaterOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSRShader` | `TSWSSRShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSRDepthShader` | `TSWSSRDepthShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSRBlurShader` | `TSWSSRBlurShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGTAOShader` | `TSWGTAOShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGTAODepthShader` | `TSWGTAODepthShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGTAOBlendShader` | `TSWGTAOBlendShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWorkerPool` | `TSWWorkerPool` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLensflareElement` | `TSWLensflareElement` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCityGeneratorUtils` | `TSWCityGeneratorUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBenchGenerator` | `TSWBenchGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHydrantGenerator` | `TSWHydrantGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWStreetlightGenerator` | `TSWStreetlightGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTrafficlightGenerator` | `TSWTrafficlightGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTrashcanGenerator` | `TSWTrashcanGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSidewalkGenerator` | `TSWSidewalkGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWStreetTreeGenerator` | `TSWStreetTreeGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVolumeRenderShader1` | `TSWVolumeRenderShader1` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSMAAEdgesShader` | `TSWSMAAEdgesShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSMAAWeightsShader` | `TSWSMAAWeightsShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSMAABlendShader` | `TSWSMAABlendShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWater2` | `TSWWater2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWater2Options` | `TSWWater2Options` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWReflectorForSSRPass` | `TSWReflectorForSSRPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWReflectorForSSRPassOptions` | `TSWReflectorForSSRPassOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSculptorUtils` | `TSWSculptorUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWebGL` | `TSWWebGL` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWebGPU` | `TSWWebGPU` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderableObject` | `TSWRenderableObject` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderableFace` | `TSWRenderableFace` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderableVertex` | `TSWRenderableVertex` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderableLine` | `TSWRenderableLine` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderableSprite` | `TSWRenderableSprite` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVOXChunk` | `TSWVOXChunk` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVOXMesh` | `TSWVOXMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVOXData3DTexture` | `TSWVOXData3DTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkyMesh` | `TSWSkyMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWaterMesh` | `TSWWaterMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWaterMeshOptions` | `TSWWaterMeshOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWater2Mesh` | `TSWWater2Mesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWater2MeshOptions` | `TSWWater2MeshOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWProjector` | `TSWProjector` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWProjectorRenderData` | `TSWProjectorRenderData` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFace` | `TSWFace` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHalfEdge` | `TSWHalfEdge` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVertexNode` | `TSWVertexNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVertexList` | `TSWVertexList` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMatrix3` | `TSWMatrix3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBox2` | `TSWBox2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLODLevel` | `TSWLODLevel` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOBB` | `TSWOBB` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEvent` | `TSWEvent` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLayers` | `TSWLayers` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDataUtils` | `TSWDataUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShapeUtils` | `TSWShapeUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEarcut` | `TSWEarcut` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorHSV` | `TSWColorHSV` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorConverter` | `TSWColorConverter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCache` | `TSWCache` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInterpolantSettings` | `TSWInterpolantSettings` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLinearInterpolant` | `TSWLinearInterpolant` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCubicInterpolant` | `TSWCubicInterpolant` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDiscreteInterpolant` | `TSWDiscreteInterpolant` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWQuaternionLinearInterpolant` | `TSWQuaternionLinearInterpolant` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFrustum` | `TSWFrustum` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLine3` | `TSWLine3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGeometryUtils` | `TSWGeometryUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLoadingManager` | `TSWLoadingManager` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMatrix2` | `TSWMatrix2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCylindrical` | `TSWCylindrical` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSpherical` | `TSWSpherical` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTriangle` | `TSWTriangle` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCapsule` | `TSWCapsule` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLut` | `TSWLut` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSphericalHarmonics3` | `TSWSphericalHarmonics3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWImprovedNoise` | `TSWImprovedNoise` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTextureUtils` | `TSWTextureUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTextureMipmap` | `TSWTextureMipmap` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGeometryGroup` | `TSWGeometryGroup` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDrawRange` | `TSWDrawRange` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSceneUtils` | `TSWSceneUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLDrawUtils` | `TSWLDrawUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTextureHelper` | `TSWTextureHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUVsDebug` | `TSWUVsDebug` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightProbeGenerator` | `TSWLightProbeGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCSMFrustum` | `TSWCSMFrustum` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGroundedSkybox` | `TSWGroundedSkybox` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCameraUtils` | `TSWCameraUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWReflectorShader` | `TSWReflectorShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRefractorShader` | `TSWRefractorShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRoomEnvironment` | `TSWRoomEnvironment` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkyShader` | `TSWSkyShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVolume` | `TSWVolume` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVolumeSlice` | `TSWVolumeSlice` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOctreeCollision` | `TSWOctreeCollision` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOctreeRayResult` | `TSWOctreeRayResult` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOctree` | `TSWOctree` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOctreeHelper` | `TSWOctreeHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightProbeHelper` | `TSWLightProbeHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPositionalAudioHelper` | `TSWPositionalAudioHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShadowMapViewer` | `TSWShadowMapViewer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWNURBSCurve` | `TSWNURBSCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWNURBSSurface` | `TSWNURBSSurface` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWNURBSVolume` | `TSWNURBSVolume` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShapePath` | `TSWShapePath` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWIntersection` | `TSWIntersection` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRaycaster` | `TSWRaycaster` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderTargetTexture` | `TSWRenderTargetTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderTarget` | `TSWRenderTarget` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInterleavedBuffer` | `TSWInterleavedBuffer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInterleavedBufferAttribute` | `TSWInterleavedBufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInstancedInterleavedBuffer` | `TSWInstancedInterleavedBuffer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGLBufferAttribute` | `TSWGLBufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInstancedBufferAttribute` | `TSWInstancedBufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFloat16BufferAttribute` | `TSWFloat16BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInt8BufferAttribute` | `TSWInt8BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUint8BufferAttribute` | `TSWUint8BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUint8ClampedBufferAttribute` | `TSWUint8ClampedBufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInt16BufferAttribute` | `TSWInt16BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUint16BufferAttribute` | `TSWUint16BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInt32BufferAttribute` | `TSWInt32BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUint32BufferAttribute` | `TSWUint32BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWACESFilmicToneMappingShader` | `TSWACESFilmicToneMappingShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAfterimageShader` | `TSWAfterimageShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBasicShader` | `TSWBasicShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBleachBypassShader` | `TSWBleachBypassShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBlendShader` | `TSWBlendShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBokehShader` | `TSWBokehShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWBrightnessContrastShader` | `TSWBrightnessContrastShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorCorrectionShader` | `TSWColorCorrectionShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorifyShader` | `TSWColorifyShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWConvolutionShader` | `TSWConvolutionShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCopyShader` | `TSWCopyShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDOFMipMapShader` | `TSWDOFMipMapShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDigitalGlitch` | `TSWDigitalGlitch` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDotScreenShader` | `TSWDotScreenShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWExposureShader` | `TSWExposureShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFXAAShader` | `TSWFXAAShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFilmShader` | `TSWFilmShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFocusShader` | `TSWFocusShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFreiChenShader` | `TSWFreiChenShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGammaCorrectionShader` | `TSWGammaCorrectionShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHalftoneShader` | `TSWHalftoneShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHorizontalBlurShader` | `TSWHorizontalBlurShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHorizontalTiltShiftShader` | `TSWHorizontalTiltShiftShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHueSaturationShader` | `TSWHueSaturationShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWKaleidoShader` | `TSWKaleidoShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLuminosityHighPassShader` | `TSWLuminosityHighPassShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLuminosityShader` | `TSWLuminosityShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMirrorShader` | `TSWMirrorShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWNormalMapShader` | `TSWNormalMapShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOutputShader` | `TSWOutputShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRGBShiftShader` | `TSWRGBShiftShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSepiaShader` | `TSWSepiaShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSobelOperatorShader` | `TSWSobelOperatorShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTechnicolorShader` | `TSWTechnicolorShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTriangleBlurShader` | `TSWTriangleBlurShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUnpackDepthRGBAShader` | `TSWUnpackDepthRGBAShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVelocityShader` | `TSWVelocityShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVerticalBlurShader` | `TSWVerticalBlurShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVerticalTiltShiftShader` | `TSWVerticalTiltShiftShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVignetteShader` | `TSWVignetteShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVolumeShader` | `TSWVolumeShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWaterRefractionShader` | `TSWWaterRefractionShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLoaderUtils` | `TSWLoaderUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnimationUtils` | `TSWAnimationUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAnimationClipCreator` | `TSWAnimationClipCreator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUniformsGroup` | `TSWUniformsGroup` | `ThreeObjC` | done | Objective-C bridge type |
| `SubsurfaceScatteringShader` (`examples/jsm/shaders/SubsurfaceScatteringShader.js`) | `SubsurfaceScatteringShader` | `ThreePostprocessing` | done | Phong subsurface scattering shader definition with thickness uniforms |
| `TSWSubsurfaceScatteringShader` | `TSWSubsurfaceScatteringShader` | `ThreeObjC` | done | Objective-C bridge type |
| `ConvexHull` (`examples/jsm/math/ConvexHull.js`) | `ConvexHull` | `ThreeHelpers` | done | Incremental convex hull with point containment, ray intersection, and object geometry input |
| `TSWConvexHull` | `TSWConvexHull` | `ThreeObjC` | done | Objective-C bridge type |
| `WebGLTextureUtils` (`examples/jsm/utils/WebGLTextureUtils.js`) | `WebGLTextureUtils` | `ThreeRenderMetal` | done | Native texture blit decompression through a Metal render target |
| `WebGPUTextureUtils` (`examples/jsm/utils/WebGPUTextureUtils.js`) | `WebGPUTextureUtils` | `ThreeRenderMetal` | done | Async native texture blit decompression through a Metal render target |
| `TSWWebGLTextureUtils` | `TSWWebGLTextureUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWebGPUTextureUtils` | `TSWWebGPUTextureUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCCDIKBoneLink` | `TSWCCDIKBoneLink` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCCDIKHelper` | `TSWCCDIKHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCCDIKIK` | `TSWCCDIKIK` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCCDIKSolver` | `TSWCCDIKSolver` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCameraHelper` | `TSWCameraHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCanvas` | `TSWCanvas` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCanvasTexture` | `TSWCanvasTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCapsuleGeometry` | `TSWCapsuleGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCatmullRomCurve3` | `TSWCatmullRomCurve3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCircleGeometry` | `TSWCircleGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWClearPass` | `TSWClearPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWClock` | `TSWClock` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColladaLoader` | `TSWColladaLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColladaResult` | `TSWColladaResult` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColor` | `TSWColor` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorCorrectionPass` | `TSWColorCorrectionPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWColorKeyframeTrack` | `TSWColorKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCompressedTexture` | `TSWCompressedTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWConeGeometry` | `TSWConeGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWControlsHost` | `TSWControlsHost` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCubeTexture` | `TSWCubeTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCubicBezierCurve` | `TSWCubicBezierCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCubicBezierCurve3` | `TSWCubicBezierCurve3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCurve2` | `TSWCurve2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCurve3` | `TSWCurve3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCylinderGeometry` | `TSWCylinderGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDRACOLoader` | `TSWDRACOLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWData3DTexture` | `TSWData3DTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDataArrayTexture` | `TSWDataArrayTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDataTexture` | `TSWDataTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDecalGeometry` | `TSWDecalGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDecalVertex` | `TSWDecalVertex` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDepthTexture` | `TSWDepthTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDirectionalLightHelper` | `TSWDirectionalLightHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDodecahedronGeometry` | `TSWDodecahedronGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDotScreenPass` | `TSWDotScreenPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDragControls` | `TSWDragControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEXRExporter` | `TSWEXRExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEdgesGeometry` | `TSWEdgesGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEffectComposer` | `TSWEffectComposer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEllipseCurve` | `TSWEllipseCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWEuler` | `TSWEuler` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFBXLoader` | `TSWFBXLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFXAAPass` | `TSWFXAAPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFilmPass` | `TSWFilmPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFirstPersonControls` | `TSWFirstPersonControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFlakesTexture` | `TSWFlakesTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFloat32BufferAttribute` | `TSWFloat32BufferAttribute` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFlyControls` | `TSWFlyControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFog` | `TSWFog` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWFogExp2` | `TSWFogExp2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGLTFExporter` | `TSWGLTFExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGLTFLoader` | `TSWGLTFLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGLTFResult` | `TSWGLTFResult` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGammaCorrectionPass` | `TSWGammaCorrectionPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGridHelper` | `TSWGridHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGyroscope` | `TSWGyroscope` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGroup` | `TSWGroup` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHalftonePass` | `TSWHalftonePass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHemisphereLight` | `TSWHemisphereLight` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWHemisphereLightHelper` | `TSWHemisphereLightHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWIcosahedronGeometry` | `TSWIcosahedronGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInstancedBufferGeometry` | `TSWInstancedBufferGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInstancedMesh` | `TSWInstancedMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWKTX2Exporter` | `TSWKTX2Exporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWKTX2Loader` | `TSWKTX2Loader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWKeyframeTrack` | `TSWKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLOD` | `TSWLOD` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLatheGeometry` | `TSWLatheGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLine` | `TSWLine` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineBasicMaterial` | `TSWLineBasicMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineCurve` | `TSWLineCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineCurve3` | `TSWLineCurve3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineDashedMaterial` | `TSWLineDashedMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineLoop` | `TSWLineLoop` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineSegments` | `TSWLineSegments` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMTLLoader` | `TSWMTLLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMapControls` | `TSWMapControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMaterialCreator` | `TSWMaterialCreator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMathUtils` | `TSWMathUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMatrix4` | `TSWMatrix4` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMorphBlendMesh` | `TSWMorphBlendMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshDepthMaterial` | `TSWMeshDepthMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshDistanceMaterial` | `TSWMeshDistanceMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshLambertMaterial` | `TSWMeshLambertMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshMatcapMaterial` | `TSWMeshMatcapMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshNormalMaterial` | `TSWMeshNormalMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshPhongMaterial` | `TSWMeshPhongMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshPhysicalMaterial` | `TSWMeshPhysicalMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshToonMaterial` | `TSWMeshToonMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWNumberKeyframeTrack` | `TSWNumberKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOBJExporter` | `TSWOBJExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOBJLoader` | `TSWOBJLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWObjectControls` | `TSWObjectControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOctahedronGeometry` | `TSWOctahedronGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOrbitControls` | `TSWOrbitControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOrthographicCamera` | `TSWOrthographicCamera` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWOutputPass` | `TSWOutputPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPLYExporter` | `TSWPLYExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPLYLoader` | `TSWPLYLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPass` | `TSWPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPath` | `TSWPath` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPixelationPass` | `TSWPixelationPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPlane` | `TSWPlane` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPlaneGeometry` | `TSWPlaneGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPlaneHelper` | `TSWPlaneHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPointLightHelper` | `TSWPointLightHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPointerLockControls` | `TSWPointerLockControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPoints` | `TSWPoints` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPointsMaterial` | `TSWPointsMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPolarGridHelper` | `TSWPolarGridHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPolyhedronGeometry` | `TSWPolyhedronGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWPositionalAudio` | `TSWPositionalAudio` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWQuadraticBezierCurve` | `TSWQuadraticBezierCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWQuadraticBezierCurve3` | `TSWQuadraticBezierCurve3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWQuaternion` | `TSWQuaternion` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWQuaternionKeyframeTrack` | `TSWQuaternionKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRGBShiftPass` | `TSWRGBShiftPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRawShaderMaterial` | `TSWRawShaderMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRay` | `TSWRay` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRectAreaLight` | `TSWRectAreaLight` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRectAreaLightHelper` | `TSWRectAreaLightHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderPass` | `TSWRenderPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRenderer` | `TSWRenderer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRingGeometry` | `TSWRingGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSTLExporter` | `TSWSTLExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSTLLoader` | `TSWSTLLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShaderMaterial` | `TSWShaderMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShaderPass` | `TSWShaderPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShadowMaterial` | `TSWShadowMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShape` | `TSWShape` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWShapeGeometry` | `TSWShapeGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkinnedMesh` | `TSWSkinnedMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkeleton` | `TSWSkeleton` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkeletonHelper` | `TSWSkeletonHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSimplexNoise` | `TSWSimplexNoise` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSky` | `TSWSky` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSAARenderPass` | `TSWSSAARenderPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSAOShader` | `TSWSAOShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSAOBlurShader` | `TSWSSAOBlurShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSAODepthShader` | `TSWSSAODepthShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSSAOShader` | `TSWSSAOShader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSelectionBox` | `TSWSelectionBox` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSobelPass` | `TSWSobelPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSplineCurve` | `TSWSplineCurve` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSpotLight` | `TSWSpotLight` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSpotLightHelper` | `TSWSpotLightHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSprite` | `TSWSprite` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSpriteMaterial` | `TSWSpriteMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWStringKeyframeTrack` | `TSWStringKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLoftGeometry` | `TSWLoftGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTAARenderPass` | `TSWTAARenderPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTechnicolorPass` | `TSWTechnicolorPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTetrahedronGeometry` | `TSWTetrahedronGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTexture` | `TSWTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTextureLoader` | `TSWTextureLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTexturePass` | `TSWTexturePass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTiltShiftPass` | `TSWTiltShiftPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTorusGeometry` | `TSWTorusGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTorusKnotGeometry` | `TSWTorusKnotGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTrackballControls` | `TSWTrackballControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTransformControls` | `TSWTransformControls` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWTubeGeometry` | `TSWTubeGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUSDZExporter` | `TSWUSDZExporter` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUniform` | `TSWUniform` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUnrealBloomPass` | `TSWUnrealBloomPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVector2` | `TSWVector2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVector3` | `TSWVector3` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVector4` | `TSWVector4` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVectorKeyframeTrack` | `TSWVectorKeyframeTrack` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVertexNormalsHelper` | `TSWVertexNormalsHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVertexTangentsHelper` | `TSWVertexTangentsHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVideoTexture` | `TSWVideoTexture` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVignettePass` | `TSWVignettePass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWireframeGeometry` | `TSWWireframeGeometry` | `ThreeObjC` | done | Objective-C bridge type |

| `ClippingContext` | `ClippingContext` | `ThreeRenderMetal` | done | Union/intersection clipping plane evaluation for ClippingGroup hierarchies |

| `GaussianSplat` | `GaussianSplat` | `ThreeObjects` | done | Gaussian splat geometry container mesh |

| `GLTFLoaderExtension` | `GLTFLoaderExtension` | `ThreeLoaders` | done | glTF loader extension plugin protocol |

| `GLTFGaussianSplatLoaderExtension` | `GLTFGaussianSplatLoaderExtension` | `ThreeLoaders` | done | KHR_gaussian_splatting glTF loader extension |

| `RoundedBoxGeometry` | `RoundedBoxGeometry` | `ThreeGeometries` | done | Rounded box geometry with corner segments and UV mapping |

| `PositionalAudioHelper` | `PositionalAudioHelper` | `ThreeHelpers` | done | Positional audio directional cone line helper |

| `OBB` | `OBB` | `ThreeMath` | done | Oriented bounding box containment and intersection tests |

| `XYZLoader` | `XYZLoader` | `ThreeLoaders` | done | XYZ and XYZRGB point cloud text loader |

| `SavePass` | `SavePass` | `ThreePostprocessing` | done | Copies the read buffer into a render target |

| `MDDLoader` | `MDDLoader` | `ThreeLoaders` | done | MDD animation loader and result |

| `MDDLoaderResult` | `MDDLoaderResult` | `ThreeLoaders` | done | MDD animation loader and result |

| `TIFFLoader` | `TIFFLoader` | `ThreeLoaders` | done | Native TIFF texture decoding through ImageIO |

| `ColorEnvironment` | `ColorEnvironment` | `ThreeObjects` | done | Uniform color PMREM environment scene |

| `MorphAnimMesh` | `MorphAnimMesh` | `ThreeAnimation` | done | Morph animation mesh with simple playback controls |

| `ShadowMesh` | `ShadowMesh` | `ThreeObjects` | done | Planar projected shadow mesh |

| `NURBSUtils` | `NURBSUtils` | `ThreeCurves` | done | NURBS basis, derivatives, surface and volume evaluation |

| `NURBSCurve` | `NURBSCurve` | `ThreeCurves` | done | NURBS curve with clone and JSON round trip |

| `NURBSSurface` | `NURBSSurface` | `ThreeCurves` | done | NURBS surface evaluator |

| `NURBSVolume` | `NURBSVolume` | `ThreeCurves` | done | NURBS volume evaluator |

| `MetalView` | `MetalView` | `ThreeRenderMetal` | done | SwiftUI view hosting PlatformMetalView and MetalRenderHost |

| `KTXLoader` | `KTXLoader` | `ThreeLoaders` | done | KTX 1 compressed texture container loader |

| `DDSLoader` | `DDSLoader` | `ThreeLoaders` | done | DDS S3TC/ETC1/BPTC compressed and uncompressed texture loader |

| `PDBLoader` | `PDBLoader` | `ThreeLoaders` | done | Protein Data Bank molecular file loader |

| `PDBLoaderResult` | `PDBLoaderResult` | `ThreeLoaders` | done | Parsed PDB atom and bond geometries |

| `GaussianSplatPLYLoader` | `GaussianSplatPLYLoader` | `ThreeLoaders` | done | Gaussian splat PLY loader with automatic spherical harmonics degree detection |

| `AnimationPathHelper` (`examples/jsm/helpers/AnimationPathHelper.js`) | `AnimationPathHelper` | `ThreeHelpers` | done | Samples position keyframe tracks into line and marker geometry |
| `DebugEnvironment` (`examples/jsm/environments/DebugEnvironment.js`) | `DebugEnvironment` | `ThreeHelpers` | done | Debug room scene with point light and emissive light boxes |
| `FontLoader` (`examples/jsm/loaders/FontLoader.js`) | `FontLoader`, `Font` | `ThreeLoaders` | done | Typeface JSON parsing, glyph outlines, and shape generation |
| `GroundedSkybox` (`examples/jsm/objects/GroundedSkybox.js`) | `GroundedSkybox`, `GroundedSkyboxError` | `ThreeHelpers` | done | Ground-projected skybox sphere with positive-dimension validation |
| `LightProbeHelper` (`examples/jsm/helpers/LightProbeHelper.js`) | `LightProbeHelper` | `ThreeHelpers` | done | Spherical-harmonic irradiance sphere rendered with vertex colors |
| `RoomEnvironment` (`examples/jsm/environments/RoomEnvironment.js`) | `RoomEnvironment` | `ThreeHelpers` | done | Procedural room environment for image-based lighting |
| `TextGeometry` (`examples/jsm/geometries/TextGeometry.js`) | `TextGeometry` | `ThreeLoaders` | done | Extruded text geometry generated from font shapes |
| `TextureHelper` (`examples/jsm/helpers/TextureHelper.js`) | `TextureHelper` | `ThreeHelpers` | done | Debug plane or box displaying a 2D, 3D, or array texture |
| `TextureHelperGPU` (`examples/jsm/helpers/TextureHelperGPU.js`) | `TextureHelperGPU` | `ThreeHelpers` | done | Node-compatible texture helper with the same native display surface |
| `LUTImageLoader` (`examples/jsm/loaders/LUTImageLoader.js`) | `LUTImageLoader`, `LUTImageResult` | `ThreeLoaders` | done | Loads vertical and horizontal LUT strips into an RGBA 3D data texture |
| `HDRCubeTextureLoader` (`examples/jsm/loaders/HDRCubeTextureLoader.js`) | `HDRCubeTextureLoader` | `ThreeLoaders` | done | Loads six HDR faces into a half-float or float cube texture |
| `Transpiler` (`examples/jsm/transpiler/Transpiler.js`) | `Transpiler` | `ThreeShaderTranspiler` | done | GLSL to Metal Shading Language transpilation for vertex and fragment stages |
| `CSMFrustum` (`examples/jsm/csm/CSMFrustum.js`) | `CSMFrustum` | `ThreeHelpers` | done | Frustum construction, cascade splitting, and camera-space conversion |
| `GlitchPass` (`examples/jsm/postprocessing/GlitchPass.js`) | `GlitchPass` | `ThreePostprocessing` | done | Digital glitch pass with heightmap, triggers, and goWild mode |
| `KMZLoader` (`examples/jsm/loaders/KMZLoader.js`) | `KMZLoader`, `KMZResult` | `ThreeLoaders` | done | Unzips KMZ archives and parses the referenced Collada model |
| `LDrawUtils` (`examples/jsm/utils/LDrawUtils.js`) | `LDrawUtils` | `ThreeHelpers` | done | Merges LDraw meshes and line segments by material in world space |
| `UVsDebug` (`examples/jsm/utils/UVsDebug.js`) | `UVsDebug` | `ThreeHelpers` | done | Draws geometry UV triangles into a debug image |
| `SceneUtils` (`examples/jsm/utils/SceneUtils.js`) | `SceneUtils` | `ThreeHelpers` | done | Instanced mesh conversion, multi-material groups, vertex reduction, sorting, and traversal |
| `VelocityShader` (`examples/jsm/shaders/VelocityShader.js`) | `VelocityShader` | `ThreePostprocessing` | done | Native velocity shader definition with current and previous projection-view matrices |
| `ShadowMapViewer` (`examples/jsm/utils/ShadowMapViewer.js`) | `ShadowMapViewer` | `ThreeHelpers` | done | Screen-space shadow map HUD viewer with native shader material |
| `LightProbeGenerator` (`examples/jsm/lights/LightProbeGenerator.js`) | `LightProbeGenerator`, `LightProbeGeneratorError` | `ThreeHelpers` | done | Generates spherical-harmonic probes from cube textures and cube render targets |
| `Volume` (`examples/jsm/misc/Volume.js`) | `Volume`, `VolumeError` | `ThreeHelpers` | done | 3D voxel volume storage, mapping, slicing, and min/max computation |
| `VolumeSlice` (`examples/jsm/misc/VolumeSlice.js`) | `VolumeSlice` | `ThreeHelpers` | done | Volume slice plane mesh with data texture repaint |
| `Octree` (`examples/jsm/math/Octree.js`) | `Octree`, `OctreeCollision`, `OctreeRayResult` | `ThreeHelpers` | done | Spatial octree build, splitting, ray traversal, and ray intersection |
| `OctreeHelper` (`examples/jsm/helpers/OctreeHelper.js`) | `OctreeHelper` | `ThreeHelpers` | done | Wireframe boxes for octree subtrees |
| `RenderPixelatedPass` (`examples/jsm/postprocessing/RenderPixelatedPass.js`) | `RenderPixelatedPass` | `ThreePostprocessing` | done | Pixelated beauty pass combining scene rendering and pixel-block quantization |
| `SMAAShader` (`examples/jsm/shaders/SMAAShader.js`) | `SMAAShader` | `ThreePostprocessing` | done | SMAA edge, weights, and blend shader definitions |
| `SMAAPass` (`examples/jsm/postprocessing/SMAAPass.js`) | `SMAAPass` | `ThreePostprocessing` | done | Three-pass SMAA edges, weights, and blend pipeline with LUT textures |
| `CubeTexturePass` (`examples/jsm/postprocessing/CubeTexturePass.js`) | `CubeTexturePass` | `ThreePostprocessing` | done | Native cube-texture background pass using an env-mapped box scene |
| `SunLight` (`examples/jsm/lights/SunLight.js`) | `SunLight` | `ThreeObjects` | done | Sun-like parallel light with shadow configuration |
| `SunLightShadow` (`examples/jsm/lights/SunLightShadow.js`) | `SunLightShadow` | `ThreeObjects` | done | Two-cascade fitting, atlas viewports, cascade data, and shadow matrices for SunLight |
| `LUTPass` (`examples/jsm/postprocessing/LUTPass.js`) | `LUTPass` | `ThreePostprocessing` | done | Lookup-table color grading pass with LUT size and intensity uniforms |
| `RenderTransitionPass` (`examples/jsm/postprocessing/RenderTransitionPass.js`) | `RenderTransitionPass` | `ThreePostprocessing` | done | Two-scene transition pass with mask texture, threshold, and mix ratio |
| `VolumeShader` (`examples/jsm/shaders/VolumeShader.js`) | `VolumeShader` | `ThreePostprocessing` | done | Raycasting volume shader definition with volume and colormap uniforms |
| `Sky` (`examples/jsm/objects/Sky.js`) | `Sky` | `ThreeObjects` | done | Preetham sky dome with cloud layers, sun disc toggle, and shader definition |
| `SimplexNoise` (`examples/jsm/math/SimplexNoise.js`) | `SimplexNoise` | `ThreeMath` | done | 2D, 3D, and 4D simplex noise with seeded permutation tables |
| `SSAARenderPass` (`examples/jsm/postprocessing/SSAARenderPass.js`) | `SSAARenderPass` | `ThreePostprocessing` | done | Jittered supersampling pass with additive sample accumulation and camera view offsets |
| `TAARenderPass` (`examples/jsm/postprocessing/TAARenderPass.js`) | `TAARenderPass` | `ThreePostprocessing` | done | Temporal anti-aliasing pass accumulating jittered samples across frames |
| `LoftGeometry` (`examples/jsm/geometries/LoftGeometry.js`) | `LoftGeometry`, `LoftGeometry.Options`, `LoftGeometry.Parameters` | `ThreeGeometries` | done | Skins cross sections with arc-length UVs, seam normals, and planar caps |
| `DecalGeometry` (`examples/jsm/geometries/DecalGeometry.js`) | `DecalGeometry`, `DecalVertex` | `ThreeHelpers` | done | Clips and projects decal geometry through a bounding box onto transformed mesh surfaces |
| `CCDIKSolver` (`examples/jsm/animation/CCDIKSolver.js`) | `CCDIKSolver`, `CCDIKHelper`, `CCDIKSolver.IK`, `CCDIKSolver.BoneLink` | `ThreeAnimation` | done | Cyclic coordinate descent IK with bone limits, blending, and chain helper |
| `Gyroscope` (`examples/jsm/misc/Gyroscope.js`) | `Gyroscope` | `ThreeHelpers` | done | Keeps local rotation as world rotation while inheriting hierarchy translation |
| `SSAOShader` (`examples/jsm/shaders/SSAOShader.js`) | `SSAOShader`, `SSAODepthShader`, `SSAOBlurShader` | `ThreePostprocessing` | done | Screen-space ambient occlusion, depth, and blur shader definitions |
| `SAOShader` (`examples/jsm/shaders/SAOShader.js`) | `SAOShader` | `ThreePostprocessing` | done | Scalable ambient obscurance shader definition |
| `MorphBlendMesh` (`examples/jsm/misc/MorphBlendMesh.js`) | `MorphBlendMesh`, `MorphBlendMesh.Animation` | `ThreeHelpers` | done | Multi-animation morph playback with mirrored loops and automatic frame ranges |
| `BufferGeometryUtils` (`examples/jsm/utils/BufferGeometryUtils.js`) | `BufferGeometryUtils` | `ThreeHelpers` | done | Merge, clone, interleave, remap, weld, group, crease, and MikkTSpace tangent geometry utilities |
| `EdgeSplitModifier` (`examples/jsm/modifiers/EdgeSplitModifier.js`) | `EdgeSplitModifier` | `ThreeHelpers` | done | Splits mesh faces at sharp edges and recomputes smooth normals within groups |
| `TessellateModifier` (`examples/jsm/modifiers/TessellateModifier.js`) | `TessellateModifier` | `ThreeHelpers` | done | Subdivides long triangle edges while interpolating attributes |
| `SelectionBox` (`examples/jsm/interactive/SelectionBox.js`) | `SelectionBox` | `ThreeHelpers` | done | Frustum-based screen selection for meshes, instanced meshes, and batched meshes |
| `potpack` (`examples/jsm/libs/potpack.module.js`) | `potpack`, `PotpackBox`, `PotpackResult` | `ThreeCodecs` | done | Native rectangle packing into a near-square container |
| `LineSegmentsGeometry` (`examples/jsm/lines/LineSegmentsGeometry.js`) | `LineSegmentsGeometry` | `ThreeHelpers` | done | Instanced segment geometry with interleaved start/end positions and colors |
| `LineGeometry` (`examples/jsm/lines/LineGeometry.js`) | `LineGeometry` | `ThreeHelpers` | done | Polyline geometry converted to instanced line segment pairs |
| `WireframeGeometry2` (`examples/jsm/lines/WireframeGeometry2.js`) | `WireframeGeometry2` | `ThreeHelpers` | done | Wide-line wireframe geometry built from a source geometry |
| `RollerCoaster` (`examples/jsm/misc/RollerCoaster.js`) | `RollerCoasterGeometry`, `RollerCoasterLiftersGeometry`, `RollerCoasterShadowGeometry`, `SkyGeometry`, `TreesGeometry` | `ThreeHelpers` | done | Procedural coaster track, lifters, shadow, sky, and tree geometries |
| `GeometryCompressionUtils` (`examples/jsm/utils/GeometryCompressionUtils.js`) | `GeometryCompressionUtils` | `ThreeHelpers` | done | Normal, position, and UV packing with default, angle, octahedral, and quantized encodings |
| `IESLoader` (`examples/jsm/loaders/IESLoader.js`) | `IESLoader` | `ThreeLoaders` | done | Photometric IES profile parser producing half-float, byte, or float red-channel data textures |
| `SkeletonUtils` (`examples/jsm/utils/SkeletonUtils.js`) | `SkeletonUtils`, `SkeletonUtils.RetargetOptions`, `clone`, `retarget`, `retargetClip` | `ThreeHelpers` | done | Skinned mesh cloning with bone rebinding, skeleton retargeting, and animation clip retargeting |
| `BVHLoader` (`examples/jsm/loaders/BVHLoader.js`) | `BVHLoader`, `BVHLoader.Result` | `ThreeLoaders` | done | Parses BVH hierarchies and motion data into a skeleton and animation clip |
| `TubePainter` (`examples/jsm/misc/TubePainter.js`) | `TubePainter` | `ThreeHelpers` | done | Paints tube meshes along point strokes with dynamic geometry updates |
| `ToonShader` (`examples/jsm/shaders/ToonShader.js`) | `ToonShader1`, `ToonShader2`, `ToonShaderHatching`, `ToonShaderDotted` | `ThreePostprocessing` | done | Stylized toon, outline, cross-hatched, and dotted shader definitions |
| `SceneOptimizer` (`examples/jsm/utils/SceneOptimizer.js`) | `SceneOptimizer`, `SceneOptimizer.Options`, `SceneOptimizerError` | `ThreeHelpers` | done | Groups compatible meshes into BatchedMesh instances and removes empty scene nodes |
| `PoissonDenoiseShader` (`examples/jsm/shaders/PoissonDenoiseShader.js`) | `PoissonDenoiseShader`, `generatePdSamplePointInitializer` | `ThreePostprocessing` | done | Edge-stopping Poisson denoise shader with generated sample vectors |
| `BokehShader2` (`examples/jsm/shaders/BokehShader2.js`) | `BokehDepthShader` | `ThreePostprocessing` | done | Depth pass shader for bokeh depth of field |
| `ParallaxBarrierEffect` (`examples/jsm/effects/ParallaxBarrierEffect.js`) | `ParallaxBarrierEffect` | `ThreePostprocessing` | done | Stereo eye render targets and interlaced parallax barrier composite effect |
| `AnaglyphEffect` (`examples/jsm/effects/AnaglyphEffect.js`) | `AnaglyphEffect` | `ThreePostprocessing` | done | Off-axis stereo cameras with Dubois red-cyan matrix composite |
| `KSPLATLoader` (`examples/jsm/loaders/KSPLATLoader.js`) | `KSPLATLoader` | `ThreeLoaders` | done | Decodes .ksplat Gaussian splat headers, sections, compression levels, and packed spherical harmonics |
| `TileCreasedNormalsPlugin` (`examples/jsm/misc/TileCreasedNormalsPlugin.js`) | `TileCreasedNormalsPlugin` | `ThreeHelpers` | done | Asynchronous creased normal computation for tile meshes |
| `LightProbeGridUtils` (`examples/jsm/lighting/LightProbeGridUtils.js`) | `LightProbeGridUtils`, `LightProbeGridUtils.Replacement` | `ThreeHelpers` | done | Replaces sun lights with fitted directional bake lights and restores them |
| `TeapotGeometry` (`examples/jsm/geometries/TeapotGeometry.js`) | `TeapotGeometry` | `ThreeGeometries` | done | Tessellates the Utah teapot Bezier patches with lid, bottom, and scale options |
| `Reflector` (`examples/jsm/objects/Reflector.js`) | `Reflector`, `Reflector.Options`, `ReflectorShader` | `ThreeHelpers` | done | Planar mirror with mirrored camera, oblique clipping, and render-target projection shader |
| `Refractor` (`examples/jsm/objects/Refractor.js`) | `Refractor`, `Refractor.Options`, `RefractorShader` | `ThreeHelpers` | done | Planar refraction with clipped virtual camera and projective texture shader |
| `Water` (`examples/jsm/objects/Water.js`) | `Water`, `Water.Options` | `ThreeHelpers` | done | Reflective water surface with animated normal distortion and Fresnel mixing |
| `SSRShader` (`examples/jsm/shaders/SSRShader.js`) | `SSRShader`, `SSRDepthShader`, `SSRBlurShader` | `ThreePostprocessing` | done | Screen-space reflection, depth, and blur shader definitions |
| `GTAOShader` (`examples/jsm/shaders/GTAOShader.js`) | `GTAOShader`, `GTAODepthShader`, `GTAOBlendShader`, `generateMagicSquareNoise` | `ThreePostprocessing` | done | Ground-truth ambient occlusion, depth, and blend shaders with magic square noise |
| `WorkerPool` (`examples/jsm/utils/WorkerPool.js`) | `WorkerPool` | `ThreeCore` | done | Native concurrent task pool with bounded worker slots and queued payloads |
| `LensflareElement` (`examples/jsm/objects/Lensflare.js`) | `LensflareElement` | `ThreeHelpers` | done | Lens flare element data type with texture, size, distance, and color |
| `Lensflare` (`examples/jsm/objects/Lensflare.js`) | `Lensflare` | `ThreeHelpers` | done | Native additive sprite lens flare with element placement along the viewport axis |
| `TSWLensflare` | `TSWLensflare` | `ThreeObjC` | done | Objective-C bridge type |
| `TreeGenerator` (`examples/jsm/generators/TreeGenerator.js`) | `TreeGenerator`, `TreeGenerator.Options` | `ThreeHelpers` | done | Procedural tapered tube tree mesh generator with fluent parameter setters |
| `createTreeMaterial` (`examples/jsm/generators/TreeGenerator.js`) | `createTreeMaterial`, `TreeMaterialParameters` | `ThreeHelpers` | done | Standard bark material for generated trees |
| `TSWTreeGenerator` | `TSWTreeGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TerrainGenerator` (`examples/jsm/generators/TerrainGenerator.js`) | `TerrainGenerator`, `TerrainGenerator.Options` | `ThreeHelpers` | done | Procedural fractal terrain with thermal erosion and height/slope sampling |
| `TSWTerrainGenerator` | `TSWTerrainGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `ForestGenerator` (`examples/jsm/generators/ForestGenerator.js`) | `ForestGenerator`, `ForestGenerator.Options` | `ThreeHelpers` | done | Instanced canopy forest generator over terrain with density and altitude placement |
| `createForestMaterial` (`examples/jsm/generators/ForestGenerator.js`) | `createForestMaterial` | `ThreeHelpers` | done | Standard foliage material for generated forests |
| `TSWForestGenerator` | `TSWForestGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWForestGeneratorOptions` | `TSWForestGeneratorOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `CarGenerator` (`examples/jsm/generators/city/CarGenerator.js`) | `CarGenerator`, `CarGenerator.Car` | `ThreeHelpers` | done | Instanced car fleet buckets with sedan, SUV, and taxi shell geometry and per-instance paint colors |
| `TSWCarGenerator` | `TSWCarGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCarGeneratorCar` | `TSWCarGeneratorCar` | `ThreeObjC` | done | Objective-C bridge type |
| `PersonGenerator` (`examples/jsm/generators/city/PersonGenerator.js`) | `PersonGenerator`, `PersonGenerator.Options` | `ThreeHelpers` | done | Instanced city pedestrians in walk and stand poses with seeded proportions and seeds |
| `TSWPersonGenerator` | `TSWPersonGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `SkyscraperGenerator` (`examples/jsm/generators/city/SkyscraperGenerator.js`) | `SkyscraperGenerator`, `SkyscraperGenerator.Options` | `ThreeHelpers` | done | Procedural masonry skyscraper with base, shaft, setback crown, and cap geometry |
| `createSkyscraperMaterial` (`examples/jsm/generators/city/SkyscraperGenerator.js`) | `createSkyscraperMaterial` | `ThreeHelpers` | done | Standard masonry material for generated skyscrapers |
| `buildingPalette`, `pickBuildingColor` (`examples/jsm/generators/city/SkyscraperGenerator.js`) | `buildingPalette`, `pickBuildingColor` | `ThreeHelpers` | done | Building color palette and deterministic seed color picker |
| `TSWSkyscraperGenerator` | `TSWSkyscraperGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSkyscraperGeneratorOptions` | `TSWSkyscraperGeneratorOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `CityGenerator` (`examples/jsm/generators/CityGenerator.js`) | `CityGenerator`, `CityGenerator.Options`, `CityGenerator.Layout`, `CityGenerator.Tower` | `ThreeHelpers` | done | City block layout, tower placement, sidewalks, road, and proxy generation |
| `createBuildingMaterial`, `createRoadMaterial` (`examples/jsm/generators/CityGenerator.js`) | `createBuildingMaterial`, `createRoadMaterial` | `ThreeHelpers` | done | Native building and road materials for generated cities |
| `TSWCityGenerator` | `TSWCityGenerator` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCityGeneratorOptions` | `TSWCityGeneratorOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `MarchingCubes` (`examples/jsm/objects/MarchingCubes.js`) | `MarchingCubes` | `ThreeHelpers` | done | Metaball marching-cubes surface generator with balls, planes, UVs, and colors |
| `TSWMarchingCubes` | `TSWMarchingCubes` | `ThreeObjC` | done | Objective-C bridge type |
| `ViewHelper` (`examples/jsm/helpers/ViewHelper.js`) | `ViewHelper`, `ViewHelper.Location` | `ThreeHelpers` | done | Native orientation gizmo with axes, label sprites, click selection, and camera animation |
| `TSWViewHelper` | `TSWViewHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `unwrapUVs` (`examples/jsm/utils/unwrapUVs.js`) | `unwrapUVs`, `UnwrapUVsOptions`, `UnwrapUVsResult`, `UnwrapUVsChart`, `UnwrapUVsMesh`, `UnwrapUVsWarnings` | `ThreeHelpers` | done | Native packed atlas UV generation over mesh hierarchies |
| `TSWUnwrapUVs` | `TSWUnwrapUVs` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUnwrapUVsOptions` | `TSWUnwrapUVsOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWUnwrapUVsResult` | `TSWUnwrapUVsResult` | `ThreeObjC` | done | Objective-C bridge type |
| `MeshletGeometryUtils`, `createMeshlets` (`examples/jsm/utils/MeshletGeometryUtils.js`) | `MeshletGeometryUtils`, `MeshletGeometryData`, `MeshletGeometryError` | `ThreeHelpers` | done | Native meshlet chunk, vertex, index, bounds, and cone data generation |
| `TSWMeshletGeometryUtils` | `TSWMeshletGeometryUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMeshletGeometryData` | `TSWMeshletGeometryData` | `ThreeObjC` | done | Objective-C bridge type |
| `JXLLoader` (`examples/jsm/loaders/JXLLoader.js`) | `JXLLoader`, `JXLLoaderError` | `ThreeLoaders` | done | Native ImageIO JPEG XL/image decoder producing linear half-float data textures |
| `TSWJXLLoader` | `TSWJXLLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `LineMaterial` (`examples/jsm/lines/LineMaterial.js`) | `LineMaterial` | `ThreeHelpers` | done | Native fat line material with width, dash, world-unit, and resolution parameters |
| `LineSegments2` (`examples/jsm/lines/LineSegments2.js`) | `LineSegments2` | `ThreeHelpers` | done | Fat line segment mesh with segment positions, colors, and distances |
| `Line2` (`examples/jsm/lines/Line2.js`) | `Line2` | `ThreeHelpers` | done | Connected fat polyline mesh |
| `Wireframe` (`examples/jsm/lines/Wireframe.js`) | `Wireframe` | `ThreeHelpers` | done | Fat wireframe mesh from source geometry |
| `TSWLineMaterial` | `TSWLineMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLineSegments2` | `TSWLineSegments2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLine2` | `TSWLine2` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWireframe` | `TSWWireframe` | `ThreeObjC` | done | Objective-C bridge type |
| `LDrawConditionalLineMaterial` (`examples/jsm/materials/LDrawConditionalLineMaterial.js`) | `LDrawConditionalLineMaterial` | `ThreeMaterials` | done | Conditional LDraw line shader material with control-point discard flag |
| `TSWLDrawConditionalLineMaterial` | `TSWLDrawConditionalLineMaterial` | `ThreeObjC` | done | Objective-C bridge type |
| `StereoEffect` (`examples/jsm/effects/StereoEffect.js`) | `StereoEffect` | `ThreeHelpers` | done | Stereo camera update and dual-eye scene rendering |
| `TSWStereoEffect` | `TSWStereoEffect` | `ThreeObjC` | done | Objective-C bridge type |
| `CSM` (`examples/jsm/csm/CSM.js`) | `CSM`, `CSM.Options` | `ThreeHelpers` | done | Cascaded shadow map light, break, and frustum management |
| `TSWCSM` | `TSWCSM` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCSMOptions` | `TSWCSMOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `CSMHelper` (`examples/jsm/csm/CSMHelper.js`) | `CSMHelper` | `ThreeHelpers` | done | Cascade frustum visualization helper with visibility toggles and disposal |
| `TSWCSMHelper` | `TSWCSMHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `CSMShader` (`examples/jsm/csm/CSMShader.js`) | `CSMShader` | `ThreeHelpers` | done | Cascade shadow shader chunks, defines, and native light material factory |
| `TSWCSMShader` | `TSWCSMShader` | `ThreeObjC` | done | Objective-C bridge type |
| `NRRDLoader` (`examples/jsm/loaders/NRRDLoader.js`) | `NRRDLoader`, `NRRDLoaderError` | `ThreeHelpers` | done | Native NRRD volume parser for raw and ASCII payloads with spacing, origin, and segmentation fields |
| `TSWNRRDLoader` | `TSWNRRDLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `RectAreaLightTexturesLib` (`examples/jsm/lights/RectAreaLightTexturesLib.js`) | `RectAreaLightTexturesLib` | `ThreeHelpers` | done | 64x64 float and half-float LTC lookup data textures for rect area lights |
| `TSWRectAreaLightTexturesLib` | `TSWRectAreaLightTexturesLib` | `ThreeObjC` | done | Objective-C bridge type |
| `VTKLoader` (`examples/jsm/loaders/VTKLoader.js`) | `VTKLoader`, `VTKLoaderError` | `ThreeLoaders` | done | Native legacy ASCII VTK geometry parser with points, polygons, normals, and colors |
| `TSWVTKLoader` | `TSWVTKLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `SimplifyModifier` (`examples/jsm/modifiers/SimplifyModifier.js`) | `SimplifyModifier`, `SimplifyModifierError` | `ThreeHelpers` | done | Native edge-collapse geometry simplification preserving indexed attributes |
| `TSWSimplifyModifier` | `TSWSimplifyModifier` | `ThreeObjC` | done | Objective-C bridge type |
| `ProgressiveLightMap` (`examples/jsm/misc/ProgressiveLightMap.js`) | `ProgressiveLightMap`, `ProgressiveLightMap.Container` | `ThreeHelpers` | done | Progressive lightmap accumulation targets, packed UVs, debug plane, and disposal |
| `TSWProgressiveLightMap` | `TSWProgressiveLightMap` | `ThreeObjC` | done | Objective-C bridge type |
| `CSMShadowNode` (`examples/jsm/csm/CSMShadowNode.js`) | `CSMShadowNode`, `CSMShadowNode.Options` | `ThreeHelpers` | done | Native cascade shadow node with breaks, frustums, light transforms, and disposal |
| `TSWCSMShadowNode` | `TSWCSMShadowNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWCSMShadowNodeOptions` | `TSWCSMShadowNodeOptions` | `ThreeObjC` | done | Objective-C bridge type |
| `SPZLoader` (`examples/jsm/loaders/SPZLoader.js`) | `SPZLoader`, `SPZLoaderError` | `ThreeLoaders` | done | Native SPZ v1-v3 Gaussian splat decoder with gzip and covariance/color conversion |
| `TSWSPZLoader` | `TSWSPZLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `UltraHDRLoader` (`examples/jsm/loaders/UltraHDRLoader.js`) | `UltraHDRLoader`, `UltraHDRLoaderError` | `ThreeLoaders` | done | Native ImageIO image decoding into linear half-float or float data textures |
| `TSWUltraHDRLoader` | `TSWUltraHDRLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `VRMLLoader` (`examples/jsm/loaders/VRMLLoader.js`) | `VRMLLoader`, `VRMLLoaderError` | `ThreeLoaders` | done | Native VRML text/byte parser for coordinate and indexed face-set shapes |
| `TSWVRMLLoader` | `TSWVRMLLoader` | `ThreeObjC` | done | Objective-C bridge type |
| `ConvexGeometry` (`examples/jsm/geometries/ConvexGeometry.js`) | `ConvexGeometry` | `ThreeHelpers` | done | Convex hull geometry from points with per-face vertices and normals |
| `TSWConvexGeometry` | `TSWConvexGeometry` | `ThreeObjC` | done | Objective-C bridge type |
| `LensflareMesh` (`examples/jsm/objects/LensflareMesh.js`) | `LensflareMesh` | `ThreeHelpers` | done | Lens flare mesh subclass with Three.js type name and element placement |
| `TSWLensflareMesh` | `TSWLensflareMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `SelectionHelper` (`examples/jsm/interactive/SelectionHelper.js`) | `SelectionHelper` | `ThreeHelpers` | done | Native normalized selection gesture tracking and rectangle state |
| `TSWSelectionHelper` | `TSWSelectionHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `InteractiveGroup` (`examples/jsm/interactive/InteractiveGroup.js`) | `InteractiveGroup` | `ThreeHelpers` | done | Interactive child group with pointer raycasting, controller tracking, and disconnect |
| `TSWInteractiveGroup` | `TSWInteractiveGroup` | `ThreeObjC` | done | Objective-C bridge type |
| `RectAreaLightUniformsLib` (`examples/jsm/lights/RectAreaLightUniformsLib.js`) | `RectAreaLightUniformsLib` | `ThreeHelpers` | done | Shared cached LTC float and half-float rect area light textures |
| `TSWRectAreaLightUniformsLib` | `TSWRectAreaLightUniformsLib` | `ThreeObjC` | done | Objective-C bridge type |
| `SSAOPass`, `SAOPass`, `GTAOPass` (`examples/jsm/postprocessing/SSAOPass.js`, `SAOPass.js`, `GTAOPass.js`) | `SSAOPass`, `SAOPass`, `GTAOPass` | `ThreePostprocessing` | done | Native AO pass configuration, render targets, sizes, rendering fallback, and disposal |
| `TSWSSAOPass` | `TSWSSAOPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSAOPass` | `TSWSAOPass` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGTAOPass` | `TSWGTAOPass` | `ThreeObjC` | done | Objective-C bridge type |
| `MaterialXLog`, `MaterialXLogCodes` (`examples/jsm/loaders/materialx/MaterialXLog.js`) | `MaterialXLog`, `MaterialXLogCodes`, `MaterialXLogCode`, `MaterialXLogEntry` | `ThreeLoaders` | done | MaterialX diagnostic codes, entries, error/warning filtering, and logging |
| `TSWMaterialXLog` | `TSWMaterialXLog` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMaterialXLogEntry` | `TSWMaterialXLogEntry` | `ThreeObjC` | done | Objective-C bridge type |
| `MaterialXUtils` (`examples/jsm/loaders/materialx/MaterialXUtils.js`) | `MaterialXUtils` | `ThreeLoaders` | done | MaterialX space, boolean, component-count, channel, and address-mode utilities |
| `TSWMaterialXUtils` | `TSWMaterialXUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `MaterialXArchive` (`examples/jsm/loaders/materialx/MaterialXArchive.js`) | `MaterialXArchive`, `MaterialXArchiveResolver`, `MaterialXArchiveError`, `isZipBuffer`, `readMtlxArchive`, `createArchiveResolver` | `ThreeLoaders` | done | Native zip detection, `.mtlx.zip` extraction, file normalization, and archive URI resolution |
| `TSWMaterialXArchive` | `TSWMaterialXArchive` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMaterialXArchiveResolver` | `TSWMaterialXArchiveResolver` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMaterialXArchiveUtilities` | `TSWMaterialXArchiveUtilities` | `ThreeObjC` | done | Objective-C bridge type |
| `OutlineEffect` (`examples/jsm/effects/OutlineEffect.js`) | `OutlineEffect`, `OutlineEffect.Parameters` | `ThreeHelpers` | done | Native outline overdraw pass setup, auto-clear handling, sizing, and disposal |
| `TSWOutlineEffect` | `TSWOutlineEffect` | `ThreeObjC` | done | Objective-C bridge type |
| `createText` (`examples/jsm/webxr/Text2D.js`) | `createText` | `ThreeHelpers` | done | Native textured text plane generation using platform text rendering |
| `TSWText2D` | `TSWText2D` | `ThreeObjC` | done | Objective-C bridge type |
| `Lighting`, `DynamicLighting`, `ClusteredLighting` (`examples/jsm/lighting/DynamicLighting.js`, `ClusteredLighting.js`) | `Lighting`, `LightingNode`, `DynamicLighting`, `ClusteredLighting` | `ThreeHelpers` | done | Native lighting strategy nodes, per-scene caching, render lifecycle, and clustered parameters |
| `TSWLighting` | `TSWLighting` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightingNode` | `TSWLightingNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWDynamicLighting` | `TSWDynamicLighting` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWClusteredLighting` | `TSWClusteredLighting` | `ThreeObjC` | done | Objective-C bridge type |
| `AsciiEffect` (`examples/jsm/effects/AsciiEffect.js`) | `AsciiEffect`, `AsciiEffect.Options` | `ThreeHelpers` | done | Native ASCII frame rendering from render-target pixel luminance with inversion and resolution options |
| `TSWAsciiEffect` | `TSWAsciiEffect` | `ThreeObjC` | done | Objective-C bridge type |
| `GPUComputationRenderer` (`examples/jsm/misc/GPUComputationRenderer.js`) | `GPUComputationRenderer`, `GPUComputationRenderer.Variable` | `ThreeHelpers` | done | Native compute-variable management, ping-pong targets, shader materials, texture creation, and disposal |
| `TSWGPUComputationRenderer` | `TSWGPUComputationRenderer` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWGPUComputationVariable` | `TSWGPUComputationVariable` | `ThreeObjC` | done | Objective-C bridge type |
| `ConvexObjectBreaker` (`examples/jsm/misc/ConvexObjectBreaker.js`) | `ConvexObjectBreaker`, `ConvexObjectBreaker.CutResult` | `ThreeHelpers` | done | Native breakable object state, impact subdivision pieces, and plane cut state |
| `TSWConvexObjectBreaker` | `TSWConvexObjectBreaker` | `ThreeObjC` | done | Objective-C bridge type |
| `TranspilerUtils` (`examples/jsm/transpiler/TranspilerUtils.js`) | `TranspilerUtils`, `TranspilerStatementInfo` | `ThreeShaderTranspiler` | done | GLSL primitive/type classification, float-type conversion, and expression statement detection |
| `TSWTranspilerUtils` | `TSWTranspilerUtils` | `ThreeObjC` | done | Objective-C bridge type |
| `ASTNode`, `Comment`, `Program`, `VariableDeclaration`, `Uniform`, `Varying`, `FunctionParameter`, `FunctionDeclaration`, `Expression`, `Ternary`, `Operator`, `Unary`, `Number`, `StringLiteral`, `Conditional`, `FunctionCall`, `Return`, `Discard`, `Continue`, `Break`, `Accessor`, `StaticElement`, `DynamicElement`, `AccessorElements`, `For`, `While`, `Switch`, `SwitchCase`, `StructMember`, `StructDefinition`, `ASTLinker` (`examples/jsm/transpiler/AST.js`) | `ASTNode` family | `ThreeShaderTranspiler` | done | Transpiler AST nodes with parent/program linking, assignment and numeric flags, type inference, statement and expression nodes, control flow, accessors, structs, and linker state |
| `InteractionManager` (`examples/jsm/interaction/InteractionManager.js`) | `InteractionManager` | `ThreeHelpers` | done | Native object registration, camera/viewport projection matrices, and transform cache |
| `TSWInteractionManager` | `TSWInteractionManager` | `ThreeObjC` | done | Objective-C bridge type |
| `MD2Character` (`examples/jsm/misc/MD2Character.js`) | `MD2Character`, `MD2Character.Config`, `MD2Character.WeaponConfig` | `ThreeLoaders` | done | Native MD2 character body/weapon loading, textures, skins, wireframe toggles, mixer animation, and updates |
| `TSWMD2Character` | `TSWMD2Character` | `ThreeObjC` | done | Objective-C bridge type |
| `LightMapper` (`examples/jsm/lighting/LightMapper.js`) | `LightMapper` | `ThreeHelpers` | done | Native object proxy baking, accumulation target, sample tracking, reset, and disposal |
| `TSWLightMapper` | `TSWLightMapper` | `ThreeObjC` | done | Objective-C bridge type |
| `LightProbeGrid` (`examples/jsm/lighting/LightProbeGrid.js`) | `LightProbeGrid` | `ThreeHelpers` | done | Native probe grid dimensions, resolution, probe positions, bounding box, and disposal |
| `LightProbeGridHelper` (`examples/jsm/helpers/LightProbeGridHelper.js`) | `LightProbeGridHelper` | `ThreeHelpers` | done | Instanced probe sphere visualization with UVW attributes and update/dispose |
| `TSWLightProbeGrid` | `TSWLightProbeGrid` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWLightProbeGridHelper` | `TSWLightProbeGridHelper` | `ThreeObjC` | done | Objective-C bridge type |
| `MD2CharacterComplex` (`examples/jsm/misc/MD2CharacterComplex.js`) | `MD2CharacterComplex`, `MD2CharacterComplex.Controls`, `MD2CharacterComplex.Config` | `ThreeLoaders` | done | Native complex MD2 character movement, speeds, controls, shared parts, skins, weapons, and animations |
| `TSWMD2CharacterComplex` | `TSWMD2CharacterComplex` | `ThreeObjC` | done | Objective-C bridge type |
| `SculptorMesh` (`examples/jsm/misc/SculptorMesh.js`) | `SculptorMesh` | `ThreeHelpers` | done | Native sculpting mesh arrays, geometry initialization, topology versions, ring/face accessors, and flags |
| `SculptorTools` (`examples/jsm/misc/SculptorTools.js`) | `SculptorTools`, `subdivisionPass`, `decimationPass`, `getFrontVertices`, `areaNormal`, `areaCenter`, `toolBrush`, `toolFlatten`, `toolInflate`, `toolSmooth`, `toolPinch`, `toolCrease`, `toolDrag`, `toolScale` | `ThreeHelpers` | done | Native sculpt tools for falloff brushes, flatten, inflate, smooth, pinch, crease, drag, scale, center/normal queries, and geometry passes |
| `TSWSculptorMesh` | `TSWSculptorMesh` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSculptorTools` | `TSWSculptorTools` | `ThreeObjC` | done | Objective-C bridge type |
| `Flow`, `InstancedFlow` (`examples/jsm/modifiers/CurveModifier.js`) | `Flow`, `InstancedFlow` | `ThreeHelpers` | done | Native curve flow state, cloned object, spline lengths, offsets, instance transforms, and curve assignment |
| `TSWFlow` | `TSWFlow` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWInstancedFlow` | `TSWInstancedFlow` | `ThreeObjC` | done | Objective-C bridge type |
| `SunLightNode`, `SunShadowNode`, `sunShadow` (`examples/jsm/lights/SunLightNode.js`, `SunShadowNode.js`) | `SunLightNode`, `SunShadowNode`, `sunShadow` | `ThreeHelpers` | done | Native sun light node direction/color setup, two-cascade fitting, atlas viewports, cascade data, TSL cascade-blend shader emission, Metal atlas rendering, node uniform/texture binding, and sunShadow factory |
| `TSWSunLightNode` | `TSWSunLightNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSunShadowNode` | `TSWSunShadowNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWSunShadowFunction` | `TSWSunShadowFunction` | `ThreeObjC` | done | Objective-C bridge type |
| `OutlinePass` (`examples/jsm/postprocessing/OutlinePass.js`) | `OutlinePass` | `ThreePostprocessing` | done | Outline post-processing pass with packed depth and mask buffers, edge detection, two-stage separable blur, additive overlay, pulse colors, pattern texture, selected-object visibility tracking, resizing, and disposal |
| `TSWOutlinePass` | `TSWOutlinePass` | `ThreeObjC` | done | Objective-C bridge type |
| `SSRPass` (`examples/jsm/postprocessing/SSRPass.js`) | `SSRPass`, `SSRPassOutput` | `ThreePostprocessing` | done | Screen-space reflection pass with beauty, normal, metalness, SSR, blur, and previous-frame target management; selective objects; bouncing; distance attenuation and Fresnel defines; resolution scaling; output modes; and ground reflector hook |
| `TSWSSRPass`, `TSWSSRPassOutput` | `TSWSSRPass`, `TSWSSRPassOutput` | `ThreeObjC` | done | Objective-C bridge types |
| `XRHandPrimitiveModel`, `XRHandMeshModel`, `XRHandModelFactory`, `XRHandModel` (`examples/jsm/webxr/XRHandPrimitiveModel.js`, `XRHandMeshModel.js`, `XRHandModelFactory.js`) | `XRHandPrimitiveModel`, `XRHandMeshModel`, `XRHandModelFactory`, `XRHandModel` | `ThreeLoaders` | done | Native hand models with sphere/box instancing, tracked joint matrices, glTF skinned hand loading with skeleton cloning, joint bone transforms, cache support, and factory profiles |
| `TSWXRHandPrimitiveModel`, `TSWXRHandMeshModel`, `TSWXRHandModelFactory`, `TSWXRHandModel` | `TSWXRHandPrimitiveModel`, `TSWXRHandMeshModel`, `TSWXRHandModelFactory`, `TSWXRHandModel` | `ThreeObjC` | done | Objective-C bridge types |
| `OculusHandModel` (`examples/jsm/webxr/OculusHandModel.js`) | `OculusHandModel` | `ThreeLoaders` | done | Oculus hand model with skinned hand mesh, index-finger tip pointer, touch-radius box intersection, and button press/release/hold callbacks |
| `TSWOculusHandModel` | `TSWOculusHandModel` | `ThreeObjC` | done | Objective-C bridge type |
| `OculusHandPointerModel` (`examples/jsm/webxr/OculusHandPointerModel.js`) | `OculusHandPointerModel` | `ThreeLoaders` | done | Hand pointer model with generated pointer cone mesh, pinch-driven scale and opacity, cursor mesh, raycaster, intersection checks, attachment state, cursor placement, and disposal |
| `TSWOculusHandPointerModel` | `TSWOculusHandPointerModel` | `ThreeObjC` | done | Objective-C bridge type |
| `XRPlanes` (`examples/jsm/webxr/XRPlanes.js`) | `XRPlanes` | `ThreeLoaders` | done | Plane detection container creating thin box meshes from polygon bounds and pose matrices, tracking additions and removals, and dispatching `planeschanged` |
| `XREstimatedLight` (`examples/jsm/webxr/XREstimatedLight.js`) | `XREstimatedLight` | `ThreeLoaders` | done | Light probe and directional light group applying spherical harmonics and primary light estimates, lifecycle events, and disposal |
| `TSWXRPlanes`, `TSWXREstimatedLight` | `TSWXRPlanes`, `TSWXREstimatedLight` | `ThreeObjC` | done | Objective-C bridge types |
| `CSS2DObject`, `CSS2DRenderer` (`examples/jsm/renderers/CSS2DRenderer.js`) | `CSS2DObject`, `CSS2DRenderer` | `ThreeHelpers` | done | Native AppKit/UIKit view-backed 2D labels with world-to-screen projection, visibility and layer handling, anchor and rotation, depth ordering, render callbacks, copy, resizing, and platform fallbacks |
| `TSWCSS2DObject`, `TSWCSS2DRenderer` | `TSWCSS2DObject`, `TSWCSS2DRenderer` | `ThreeObjC` | done | Objective-C bridge types |
| `CSS3DObject`, `CSS3DSprite`, `CSS3DRenderer` (`examples/jsm/renderers/CSS3DRenderer.js`) | `CSS3DObject`, `CSS3DSprite`, `CSS3DRenderer` | `ThreeHelpers` | done | Native view-backed CSS3D objects with Core Animation 3D transforms, camera projection, billboard sprites with 2D rotation, cached transforms, visibility hiding, callbacks, resizing, and copy |
| `TSWCSS3DObject`, `TSWCSS3DSprite`, `TSWCSS3DRenderer` | `TSWCSS3DObject`, `TSWCSS3DSprite`, `TSWCSS3DRenderer` | `ThreeObjC` | done | Objective-C bridge types |
| `LightProbeGridHelperWebGL` (`examples/jsm/helpers/LightProbeGridHelperWebGL.js`) | `LightProbeGridHelperWebGL` | `ThreeHelpers` | done | Instanced probe sphere visualization with L2 SH atlas shader, UVW attributes, probe resolution uniforms, update and disposal |
| `RapierHelper` (`examples/jsm/helpers/RapierHelper.js`) | `RapierHelper` | `ThreeHelpers` | done | Debug line helper that builds vertex and color attributes from a physics debug-render callback |
| `TSWLightProbeGridHelperWebGL`, `TSWRapierHelper` | `TSWLightProbeGridHelperWebGL`, `TSWRapierHelper` | `ThreeObjC` | done | Objective-C bridge types |
| Metal render target depth sampling | `MetalRenderTarget.depthTextureView` | `ThreeRenderMetal` | done | Sampled wrapper over the depth attachment, registered for shader uniform binding |
| Zstandard codec (`ThreeCodecs`) | `Zstd`, `ZstdError` | `ThreeCodecs` | done | Native RFC 8878 frame decoder: raw/RLE/compressed blocks, Huffman literals, FSE sequence tables, repeat offsets, multi-block frames, XXH64 checksum validation, and typed errors |
| Zstandard Objective-C bridge (`ThreeCodecs`) | `TSWZstd` | `ThreeObjC` | done | Objective-C bridge type |
| `mxHextileComputeBlendWeights`, `mxHextileCoord` (`examples/jsm/loaders/materialx/MaterialXHextile.js`) | `mxHextileComputeBlendWeights`, `mxHextileCoord` | `ThreeNodes` | done | Full TSL node-graph migration: hextile hash, Schlick gain, blend weight normalization, rotated/scaled tile sampling, derivatives, and falloff weighting |
| `bumpNormal` (`examples/jsm/generators/city/CityGeneratorUtils.js`) | `bumpNormal` | `ThreeNodes` | done | Full TSL node-graph migration of derivative-based surface-gradient bump normal from world-space height |
| `parseMaterialXNodeTree`, `parseMaterialXText` (`examples/jsm/loaders/materialx/parse/MaterialXParser.js`) | `parseMaterialXNodeTree`, `parseMaterialXText`, `MaterialXXMLNode`, `MaterialXParseError` | `ThreeLoaders` | done | Native XMLParser-backed MaterialX element tree parser with descendants, callbacks, node paths, and validation errors |
| `TSWMaterialXXMLNode` | `TSWMaterialXXMLNode` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWMaterialXParser` | `TSWMaterialXParser` | `ThreeObjC` | done | Objective-C bridge type |
| `resolveNodeDef`, `getNodeDefNames` (`examples/jsm/loaders/materialx/MaterialXNodeDefs.js`) | `MaterialXNodeDefs`, `MaterialXNodeDef`, `MaterialXNodeDefInput`, `resolveNodeDef`, `getNodeDefNames` | `ThreeLoaders` | done | MaterialX standard-library nodedef registry with 755 definitions, category lookup, version compatibility, output and input matching, explicit and document nodedef resolution |
| `TSWMaterialXNodeDefs`, `TSWMaterialXNodeDef`, `TSWMaterialXNodeDefInput` | `TSWMaterialXNodeDefs`, `TSWMaterialXNodeDef`, `TSWMaterialXNodeDefInput` | `ThreeObjC` | done | Objective-C bridge types |
| `CityGeneratorUtils` (`examples/jsm/generators/city/CityGeneratorUtils.js`) | `CityGeneratorUtils` | `ThreeHelpers` | done | Indexes and tags geometry parts for city generators |
| `InstancedMeshGenerator` (`examples/jsm/generators/city/InstancedMeshGenerator.js`) | `InstancedMeshGenerator` | `ThreeHelpers` | done | Builds reusable instanced meshes from placement matrices |
| `BenchGenerator` (`examples/jsm/generators/city/BenchGenerator.js`) | `BenchGenerator` | `ThreeHelpers` | done | Merged box bench geometry with instanced placement entries |
| `HydrantGenerator` (`examples/jsm/generators/city/HydrantGenerator.js`) | `HydrantGenerator` | `ThreeHelpers` | done | Merged cylinder and dome fire hydrant parts |
| `StreetlightGenerator` (`examples/jsm/generators/city/StreetlightGenerator.js`) | `StreetlightGenerator` | `ThreeHelpers` | done | Merged streetlight pole, arm, head, and lens parts |
| `TrafficlightGenerator` (`examples/jsm/generators/city/TrafficlightGenerator.js`) | `TrafficlightGenerator` | `ThreeHelpers` | done | Merged traffic light housing, pole, and colored lens discs |
| `TrashcanGenerator` (`examples/jsm/generators/city/TrashcanGenerator.js`) | `TrashcanGenerator` | `ThreeHelpers` | done | Merged trash can drum, rim, bag, and mound parts |
| `SidewalkGenerator` (`examples/jsm/generators/city/SidewalkGenerator.js`) | `SidewalkGenerator`, `createInstances`, `updateInstances` | `ThreeHelpers` | done | Extruded rounded sidewalk slabs and curb rings as instanced meshes |
| `StreetTreeGenerator` (`examples/jsm/generators/city/StreetTreeGenerator.js`) | `StreetTreeGenerator` | `ThreeHelpers` | done | Merged tree trunk, limbs, foliage clumps, and grate instances |
| `VolumeRenderShader1` (`examples/jsm/shaders/VolumeShader.js`) | `VolumeRenderShader1` | `ThreePostprocessing` | done | Volume ray-march shader definition with colormap and transfer controls |
| `SMAAEdgesShader`, `SMAAWeightsShader`, `SMAABlendShader` (`examples/jsm/shaders/SMAAShader.js`) | `SMAAEdgesShader`, `SMAAWeightsShader`, `SMAABlendShader` | `ThreePostprocessing` | done | SMAA edge, weight, and blend shader definitions |
| `Water` (`examples/jsm/objects/Water2.js`, exported as `Water2`) | `Water2`, `Water2.Options` | `ThreeHelpers` | done | Dual reflection and refraction water with flowing normal maps |
| `ReflectorForSSRPass` (`examples/jsm/objects/ReflectorForSSRPass.js`) | `ReflectorForSSRPass`, `ReflectorForSSRPass.Options` | `ThreeHelpers` | done | SSR reflector with doRender reflection target and Fresnel opacity uniform |
| `SculptorUtils` (`examples/jsm/misc/SculptorUtils.js`) | `SculptorUtils` | `ThreeHelpers` | done | Sculpting array helpers, ray-triangle intersection, sphere triangle test, and falloff |
| `WebGL` (`examples/jsm/capabilities/WebGL.js`) | `WebGL` | `ThreeRenderMetal` | done | Native capability utility reporting WebGL unavailable and directing to MetalRenderer |
| `WebGPU` (`examples/jsm/capabilities/WebGPU.js`) | `WebGPU` | `ThreeRenderMetal` | done | Native capability utility reporting WebGPU unavailable and directing to MetalRenderer |
| `RenderableObject` (`examples/jsm/renderers/Projector.js`) | `RenderableObject` | `ThreeHelpers` | done | Projected object entry with id, projection, depth, and render order |
| `RenderableFace` (`examples/jsm/renderers/Projector.js`) | `RenderableFace` | `ThreeHelpers` | done | Projected triangle face with vertices, colors, normals, uvs, and material |
| `RenderableVertex` (`examples/jsm/renderers/Projector.js`) | `RenderableVertex` | `ThreeHelpers` | done | Projected vertex with world and screen coordinates and copy operation |
| `RenderableLine` (`examples/jsm/renderers/Projector.js`) | `RenderableLine` | `ThreeHelpers` | done | Projected line entry with endpoints, vertex colors, and material |
| `RenderableSprite` (`examples/jsm/renderers/Projector.js`) | `RenderableSprite` | `ThreeHelpers` | done | Projected sprite entry with position, rotation, scale, and material |
| `VOXMesh` (`examples/jsm/loaders/VOXLoader.js`) | `VOXMesh` | `ThreeLoaders` | done | Deprecated voxel mesh wrapper around buildMesh |
| `VOXData3DTexture` (`examples/jsm/loaders/VOXLoader.js`) | `VOXData3DTexture` | `ThreeLoaders` | done | Deprecated 3D palette texture wrapper around buildData3DTexture |
| `SkyMesh` (`examples/jsm/objects/SkyMesh.js`) | `SkyMesh` | `ThreeObjects` | done | Native sky mesh with Preetham shader and cloud uniforms |
| `WaterMesh` (`examples/jsm/objects/WaterMesh.js`) | `WaterMesh`, `WaterMesh.Options` | `ThreeObjects` | done | Native reflective water mesh with flowing normals and Fresnel scattering |
| `WaterMesh` (`examples/jsm/objects/Water2Mesh.js`) | `Water2Mesh`, `Water2Mesh.Options` | `ThreeObjects` | done | Native dual-flow water mesh with two normal maps |
| `Projector` (`examples/jsm/renderers/Projector.js`) | `Projector`, `Projector.RenderData` | `ThreeHelpers` | done | Legacy scene projector producing renderable faces, lines, and sprites |
| `Face` (`examples/jsm/math/ConvexHull.js`) | `Face` | `ThreeHelpers` | done | Convex hull face with plane computation and point distance |
| `HalfEdge` (`examples/jsm/math/ConvexHull.js`) | `HalfEdge` | `ThreeHelpers` | done | Convex hull half-edge with twins, length, and endpoints |
| `VertexNode` (`examples/jsm/math/ConvexHull.js`) | `VertexNode` | `ThreeHelpers` | done | Convex hull doubly linked vertex node |
| `VertexList` (`examples/jsm/math/ConvexHull.js`) | `VertexList` | `ThreeHelpers` | done | Convex hull doubly linked vertex list with insert and removal |

| `IFFParser` (`examples/jsm/loaders/lwo/IFFParser.js`) | `IFFParser` | `ThreeLoaders` | done | Big-endian IFF reader and LightWave Object tree parser covering LWO2 and LWO3 forms, surfaces, layers, points, polygon lists, UV and discontinuous mappings, morph targets, tags, clips, texturing forms, and nodal blocks |
| `LWO2Parser` (`examples/jsm/loaders/lwo/LWO2Parser.js`) | `LWO2Parser` | `ThreeLoaders` | done | LWO2 chunk parser for the IFF tree |
| `LWO3Parser` (`examples/jsm/loaders/lwo/LWO3Parser.js`) | `LWO3Parser` | `ThreeLoaders` | done | LWO3 chunk parser for the IFF tree |
| `TSWIFFParser`, `TSWLWO2Parser`, `TSWLWO3Parser` | `TSWIFFParser`, `TSWLWO2Parser`, `TSWLWO3Parser` | `ThreeObjC` | done | Objective-C bridge types |

| `LWOLoader` (`examples/jsm/loaders/LWOLoader.js`) | `LWOLoader` | `ThreeLoaders` | done | LightWave Object loader producing meshes, points, line segments, grouped materials, pivots, UV maps, morph targets, and material attributes for LWO2 and LWO3 |
| `LWOLoadResult` | `LWOLoadResult` | `ThreeLoaders` | done | Container for parsed LWO meshes and materials |
| `TSWLWOLoader`, `TSWLWOLoadResult` | `TSWLWOLoader`, `TSWLWOLoadResult` | `ThreeObjC` | done | Objective-C bridge types |

| `SVGObject`, `SVGRenderer`, `SVGElement` (`examples/jsm/renderers/SVGRenderer.js`) | `SVGObject`, `SVGRenderer`, `SVGElement` | `ThreeHelpers` | done | Native SVG element tree renderer with projected faces, lines, sprites, SVG objects, basic lighting and normal shading, overdraw expansion, path batching, clear, precision, quality, and render statistics |
| `TSWSVGElement`, `TSWSVGObject`, `TSWSVGRenderer` | `TSWSVGElement`, `TSWSVGObject`, `TSWSVGRenderer` | `ThreeObjC` | done | Objective-C bridge types |

| `HTMLMesh` (`examples/jsm/interactive/HTMLMesh.js`) | `HTMLMesh` | `ThreeHelpers` | done | Native AppKit/UIKit view-backed texture plane with view snapshot, plane sizing, texture refresh, event forwarding, and disposal |
| `TSWHTMLMesh` | `TSWHTMLMesh` | `ThreeObjC` | done | Objective-C bridge type |

| `MaskPass`, `ClearMaskPass` (`examples/jsm/postprocessing/MaskPass.js`) | `MaskPass`, `ClearMaskPass` | `ThreePostprocessing` | done | Stencil-mask post-processing passes with inverse mask, clear behavior, read/write buffer rendering, and composer mask-active tracking |
| `TSWMaskPass`, `TSWClearMaskPass` | `TSWMaskPass`, `TSWClearMaskPass` | `ThreeObjC` | done | Objective-C bridge types |

| `getBitonicFlipIndices`, `getBitonicDisperseIndices` (`examples/jsm/gpgpu/BitonicSort.js`) | `getBitonicFlipIndices`, `getBitonicDisperseIndices` | `ThreeNodes` | done | Bitonic sort TSL helper function nodes returning paired comparison indices |
| `DRACO_GLTF_CONFIG` (`examples/jsm/loaders/DRACOLoader.js`) | `DRACO_GLTF_CONFIG` | `ThreeLoaders` | done | Relative Draco glTF asset paths preserved for API compatibility |

| `parseStrings`, `parseId`, `parseFloats`, `parseInts`, `getElementsByTagName` (`examples/jsm/loaders/collada/ColladaParser.js`) | `parseStrings`, `parseId`, `parseFloats`, `parseInts`, `getElementsByTagName` | `ThreeLoaders` | done | Collada parsing utilities for whitespace token lists, identifier prefixes, numeric arrays, and direct child XML element lookup |
| `TSWColladaParserUtils` | `TSWColladaParserUtils` | `ThreeObjC` | done | Objective-C bridge type for Collada parsing utilities |

| `Sculptor` (`examples/jsm/misc/Sculptor.js`) | `Sculptor` | `ThreeHelpers` | done | Brush sculpting controller with tool presets, validation, ray and pointer picking, strokes, drag and scale gestures, geometry synchronization, bounds, hit queries, and disposal |
| `TSWSculptor` | `TSWSculptor` | `ThreeObjC` | done | Objective-C bridge type |

| `LightProbeGridWebGL` (`examples/jsm/lighting/LightProbeGridWebGL.js`) | `LightProbeGridWebGL` | `ThreeHelpers` | done | Native Metal-backed probe bake with cubemap face rendering, L2 SH projection, seven-sub-volume padded RGBA atlas, range and bounce options, bounds, and disposal |
| `LightProbeGridWebGLError` | `LightProbeGridWebGLError` | `ThreeHelpers` | done | Bake validation error cases |
| `TSWLightProbeGridWebGL` | `TSWLightProbeGridWebGL` | `ThreeObjC` | done | Objective-C bridge type |

| `WoodNodeMaterial` (`examples/jsm/materials/WoodNodeMaterial.js`) | `WoodNodeMaterial` | `ThreeNodes` | done | Procedural wood node material with native MSL color graph, presets, clearcoat parameters, and default teak/raw initialization |
| `WoodGenuses` | `WoodGenuses` | `ThreeNodes` | done | Available wood genus names |
| `Finishes` | `Finishes` | `ThreeNodes` | done | Available wood finish names |
| `GetWoodPreset` | `GetWoodPreset` | `ThreeNodes` | done | Typed wood preset lookup with finish clearcoat values |
| `WoodPreset` | `WoodPreset` | `ThreeNodes` | done | Wood preset value type |
| `TSWWoodPreset` | `TSWWoodPreset` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWWoodNodeMaterial` | `TSWWoodNodeMaterial` | `ThreeObjC` | done | Objective-C bridge type |

| `VRButton` (`examples/jsm/webxr/VRButton.js`) | `VRButton` | `ThreeLoaders` | done | Native platform button with session request and end labels |
| `ARButton` (`examples/jsm/webxr/ARButton.js`) | `ARButton` | `ThreeLoaders` | done | Native platform button with immersive AR session request |
| `XRButton` (`examples/jsm/webxr/XRButton.js`) | `XRButton` | `ThreeLoaders` | done | Native platform button with AR-then-VR fallback |
| `XRButtonElement` | `XRButtonElement` | `ThreeLoaders` | done | Native platform button wrapper with title, enabled state, opacity, and click simulation |
| `XRButtonSession` | `XRButtonSession` | `ThreeLoaders` | done | Native session token with end notification |
| `XRButtonSessionRequest` | `XRButtonSessionRequest` | `ThreeLoaders` | done | Native session request handler typealias |
| `XRButtonSessionOffer` | `XRButtonSessionOffer` | `ThreeLoaders` | done | Native session offer handler typealias |
| `TSWXRButtonSession` | `TSWXRButtonSession` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWXRButtonElement` | `TSWXRButtonElement` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWVRButton` | `TSWVRButton` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWARButton` | `TSWARButton` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWXRButton` | `TSWXRButton` | `ThreeObjC` | done | Objective-C bridge type |

| `AmmoPhysics` (`examples/jsm/physics/AmmoPhysics.js`) | `AmmoPhysics` | `ThreeLoaders` | done | Native rigid-body adapter with scene and mesh setup, positions, stepping, and disposal |
| `JoltPhysics` (`examples/jsm/physics/JoltPhysics.js`) | `JoltPhysics` | `ThreeLoaders` | done | Native rigid-body adapter with scene, mesh, velocity, position, stepping, and disposal |
| `RapierPhysics` (`examples/jsm/physics/RapierPhysics.js`) | `RapierPhysics` | `ThreeLoaders` | done | Native rigid-body adapter with removal, velocities, impulses, heightfield, stepping, and disposal |
| `NativePhysicsBody` | `NativePhysicsBody` | `ThreeLoaders` | done | Native rigid body state, velocity, shape, mass, and restitution |
| `TSWNativePhysicsBody` | `TSWNativePhysicsBody` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWAmmoPhysics` | `TSWAmmoPhysics` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWJoltPhysics` | `TSWJoltPhysics` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWRapierPhysics` | `TSWRapierPhysics` | `ThreeObjC` | done | Objective-C bridge type |

| `XRControllerModelFactory` (`examples/jsm/webxr/XRControllerModelFactory.js`) | `XRControllerModelFactory` | `ThreeLoaders` | done | Native controller model factory with profile resolution, model loading, asset cache, connect/disconnect lifecycle, and onLoad callback |
| `XRControllerModel` | `XRControllerModel` | `ThreeLoaders` | done | Controller model group with motion controller and environment map propagation |
| `XRControllerMotionController` | `XRControllerMotionController` | `ThreeLoaders` | done | Resolved input source, profile, and asset path state |
| `XRControllerModelFactoryError` | `XRControllerModelFactoryError` | `ThreeLoaders` | done | Missing loader error |
| `XRControllerProfileResolver` | `XRControllerProfileResolver` | `ThreeLoaders` | done | Profile resolver typealias |
| `XRControllerModelLoader` | `XRControllerModelLoader` | `ThreeLoaders` | done | Model loader typealias |
| `TSWXRControllerModelFactory` | `TSWXRControllerModelFactory` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWXRControllerModel` | `TSWXRControllerModel` | `ThreeObjC` | done | Objective-C bridge type |
| `TSWXRControllerMotionController` | `TSWXRControllerMotionController` | `ThreeObjC` | done | Objective-C bridge type |

| `setupWebGLXRFallback` (`examples/jsm/webxr/WebGLXRFallback.js`) | `setupWebGLXRFallback` | `ThreeLoaders` | done | Native Metal XR fallback entry point that keeps the active renderer |
| `TSWWebGLXRFallback` | `TSWWebGLXRFallback` | `ThreeObjC` | done | Objective-C bridge type |

| `hash2d`, `hash3d`, `voronoi2d`, `voronoi3d` (`examples/jsm/tsl/math/voronoiNoise.js`) | `hash2d`, `hash3d`, `voronoi2d`, `voronoi3d` | `ThreeNodes` | done | Native MSL hash and animated Voronoi noise function nodes |
| `permute`, `snoise`, `snoiseVec3`, `curlNoise` (`examples/jsm/tsl/math/curlNoise.js`) | `permute`, `snoise`, `snoiseVec3`, `curlNoise` | `ThreeNodes` | done | Native MSL simplex noise, vector samples, permutation, and curl noise function nodes |

| `getGroundProjectedNormal` (`examples/jsm/tsl/utils/GroundedSkybox.js`) | `getGroundProjectedNormal` | `ThreeNodes` | done | TSL ground-clipped sphere projection function node |
| `bindAnalyticNoise` (`examples/jsm/tsl/utils/RNoise.js`) | `bindAnalyticNoise` | `ThreeNodes` | done | TSL texture-free analytic R2 noise function builder |

| `D_GTR`, `SmithG`, `GeometryTerm`, `F_Schlick`, `getSpecularDominantFactor`, `equirectUvToDir`, `equirectDirPdf`, `misPowerHeuristic` (`examples/jsm/tsl/utils/SpecularHelpers.js`) | `D_GTR`, `SmithG`, `GeometryTerm`, `F_Schlick`, `getSpecularDominantFactor`, `equirectUvToDir`, `equirectDirPdf`, `misPowerHeuristic` | `ThreeNodes` | done | Native MSL microfacet BRDF and equirectangular sampling helper function nodes |
| `ggxReflectionSample` | `ggxReflectionSample` | `ThreeNodes` | done | GGX/VNDF reflection sampler returning a reflection struct node |
| `ENV_RAY_LENGTH`, `ENV_RAY_LENGTH_THRESHOLD` | `ENV_RAY_LENGTH`, `ENV_RAY_LENGTH_THRESHOLD` | `ThreeNodes` | done | Environment miss sentinel and classification threshold constants |

| `clipAABB`, `flickerReduction`, `computeHaltonOffsets` (`examples/jsm/tsl/utils/TAAUtils.js`) | `clipAABB`, `flickerReduction`, `computeHaltonOffsets` | `ThreeNodes` | done | TSL temporal AA AABB clipping, flicker reduction, and Halton jitter offset helpers |

| `barrelUV`, `barrelMask` (`examples/jsm/tsl/display/CRT.js`) | `barrelUV`, `barrelMask` | `ThreeNodes` | done | TSL barrel distortion UV and bounds mask nodes |
| `bayer16` (`examples/jsm/tsl/math/Bayer.js`) | `bayer16` | `ThreeNodes` | done | Generated 16x16 Bayer matrix texture sampling node |

| `sepia` (`examples/jsm/tsl/display/Sepia.js`) | `sepia` | `ThreeNodes` | done | TSL sepia color grading node |
| `circle` (`examples/jsm/tsl/display/Shape.js`) | `circle` | `ThreeNodes` | done | TSL radial gradient mask node |
| `bleach` (`examples/jsm/tsl/display/BleachBypass.js`) | `bleach` | `ThreeNodes` | done | TSL bleach bypass color effect node |

| `motionBlur` (`examples/jsm/tsl/display/MotionBlur.js`) | `motionBlur` | `ThreeNodes` | done | TSL multi-sample texture motion blur node |
| `boxBlur` (`examples/jsm/tsl/display/boxBlur.js`) | `boxBlur` | `ThreeNodes` | done | TSL single-pass 2D box blur node with separation and optional premultiplied alpha |
| `radialBlur` (`examples/jsm/tsl/display/radialBlur.js`) | `radialBlur` | `ThreeNodes` | done | TSL radial screen-space blur node with decay, center, and exposure controls |
| `depthAwareBlend` (`examples/jsm/tsl/display/depthAwareBlend.js`) | `depthAwareBlend` | `ThreeNodes` | done | TSL Poisson-disk depth-aware scene and effect blend node |
| `depthAwareBlur` (`examples/jsm/tsl/display/depthAwareBlur.js`) | `depthAwareBlur` | `ThreeNodes` | done | TSL separable 5-tap depth-aware blur node with perspective and logarithmic depth support |
| `hashBlur` (`examples/jsm/tsl/display/hashBlur.js`) | `hashBlur` | `ThreeNodes` | done | TSL random-tap texture hash blur node with optional premultiplied alpha |
| `lensDirt` (`examples/jsm/tsl/display/lensDirt.js`) | `lensDirt` | `ThreeNodes` | done | TSL scene and dirt texture lens dirt node |

| `rgbShift` (`examples/jsm/tsl/display/RGBShiftNode.js`) | `rgbShift` | `ThreeNodes` | done | TSL RGB channel shift node |
| `dotScreen` (`examples/jsm/tsl/display/DotScreenNode.js`) | `dotScreen` | `ThreeNodes` | done | TSL dot-screen halftone node |
| `chromaticAberration` (`examples/jsm/tsl/display/ChromaticAberrationNode.js`) | `chromaticAberration` | `ThreeNodes` | done | TSL radial chromatic aberration node |

| `sobel` (`examples/jsm/tsl/display/SobelOperatorNode.js`) | `sobel` | `ThreeNodes` | done | TSL Sobel edge-detection gradient node |
| `transition` (`examples/jsm/tsl/display/TransitionNode.js`) | `transition` | `ThreeNodes` | done | TSL scene transition blend with optional mask texture |

| `sharpen` (`examples/jsm/tsl/display/SharpenNode.js`) | `sharpen` | `ThreeNodes` | done | TSL contrast-adaptive RCAS sharpening node with optional denoise attenuation |

| `softParticles` (`examples/jsm/tsl/utils/SoftParticles.js`) | `softParticles` | `ThreeNodes` | done | TSL soft-particle opacity node with depth comparison and contrast curve |

| `sampleCurrentDepth`, `samplePreviousDepth` (`examples/jsm/tsl/utils/TAAUtils.js`) | `sampleCurrentDepth`, `samplePreviousDepth` | `ThreeNodes` | done | TSL neighboring depth selection and previous-depth reprojection nodes |

| `colorBleeding`, `scanlines`, `vignette` (`examples/jsm/tsl/display/CRT.js`) | `colorBleeding`, `scanlines`, `vignette` | `ThreeNodes` | done | TSL CRT color bleeding, animated scanline, and vignette nodes |
| `bayerDither` (`examples/jsm/tsl/math/Bayer.js`) | `bayerDither` | `ThreeNodes` | done | TSL 4x4 Bayer dither offset node |

| `film` (`examples/jsm/tsl/display/FilmNode.js`) | `film` | `ThreeNodes` | done | TSL procedural film grain node with intensity, UV, and time controls |

| `lut3D` (`examples/jsm/tsl/display/Lut3DNode.js`) | `lut3D` | `ThreeNodes` | done | TSL 3D lookup table color grading node |
| `texture3D` | `texture3D` | `ThreeNodes` | done | 3D texture sampling node helper |

| `lightProbeGridIrradiance`, `ATLAS_PADDING` (`examples/jsm/tsl/lighting/LightProbeGridNode.js`) | `lightProbeGridIrradiance`, `ATLAS_PADDING` | `ThreeHelpers` | done | TSL baked light-probe atlas sampling and L2 SH irradiance evaluation |

| `gaussianBlur`, `premultipliedGaussianBlur` (`examples/jsm/tsl/display/GaussianBlurNode.js`) | `gaussianBlur`, `premultipliedGaussianBlur` | `ThreeNodes` | done | TSL separable Gaussian blur pass with premultiplied-alpha mode |

| `bilateralBlur` (`examples/jsm/tsl/display/BilateralBlurNode.js`) | `bilateralBlur` | `ThreeNodes` | done | TSL separable bilateral blur pass with luminance edge weighting |

| `TSWAnaglyphAlgorithm`, `TSWAnaglyphColorMode` | `TSWAnaglyphAlgorithm`, `TSWAnaglyphColorMode` | `ThreeObjC` | done | Objective-C bridge enum constant classes |
| `AnaglyphAlgorithm`, `AnaglyphColorMode` (`examples/jsm/tsl/display/AnaglyphPassNode.js`) | `AnaglyphAlgorithm`, `AnaglyphColorMode` | `ThreeNodes` | done | Stereo anaglyph algorithm and color mode string enums |

| `denoise` (`examples/jsm/tsl/display/DenoiseNode.js`) | `denoise` | `ThreeNodes` | done | TSL 16-tap luminance, depth, and normal weighted denoise node |

| `fxaa` (`examples/jsm/tsl/display/FXAANode.js`) | `fxaa` | `ThreeNodes` | done | TSL luminance-edge FXAA anti-aliasing node |

| `smaa` (`examples/jsm/tsl/display/SMAANode.js`) | `smaa` | `ThreeNodes` | done | TSL morphological luminance-edge anti-aliasing node |

| `BokehShader2` (`examples/jsm/shaders/BokehShader2.js` alias) | `BokehShader2` | `ThreePostprocessing` | done | Addons alias for the Bokeh depth-of-field shader |

| `afterImage` (`examples/jsm/tsl/display/AfterImageNode.js`) | `afterImage` | `ThreeNodes` | done | TSL after-image trail node combining current and previous texture frames |

| `parallaxBarrierPass` (`examples/jsm/tsl/display/ParallaxBarrierPassNode.js`) | `parallaxBarrierPass` | `ThreeNodes` | done | Native stereo texture combiner alternating left and right rows |
| `stereoPass` (`examples/jsm/tsl/display/StereoPassNode.js`) | `stereoPass` | `ThreeNodes` | done | Native stereo texture combiner placing left and right views side by side |

| `anaglyphPass` (`examples/jsm/tsl/display/AnaglyphPassNode.js`) | `anaglyphPass` | `ThreeNodes` | done | Anaglyph texture combiner with all algorithm and color mode matrices |

| `dof` (`examples/jsm/tsl/display/DepthOfFieldNode.js`) | `dof` | `ThreeNodes` | done | Native depth-based disc blur over color and depth texture nodes |

| `godrays` (`examples/jsm/tsl/display/GodraysNode.js`) | `godrays` | `ThreeNodes` | done | Native radial god-ray accumulation over a texture node |
| `fsr1` (`examples/jsm/tsl/display/FSR1Node.js`) | `fsr1` | `ThreeNodes` | done | Native sharpened spatial upscale filter over a texture node |
| `temporalReproject` (`examples/jsm/tsl/display/TemporalReprojectNode.js`) | `temporalReproject` | `ThreeNodes` | done | Native current and history texture blend with damp control |

| `taau` (`examples/jsm/tsl/display/TAAUNode.js`) | `taau` | `ThreeNodes` | done | Native temporal anti-aliasing upscale blend with neighborhood color clamping |
| `traa` (`examples/jsm/tsl/display/TRAANode.js`) | `traa` | `ThreeNodes` | done | Native temporal reprojection anti-aliasing blend with history clamping |
| `recurrentDenoise` (`examples/jsm/tsl/display/RecurrentDenoiseNode.js`) | `recurrentDenoise` | `ThreeNodes` | done | Native recurrent denoise combining filtered frame and history texture |
| `retroPass` (`examples/jsm/tsl/display/RetroPassNode.js`) | `retroPass` | `ThreeNodes` | done | Native pixelation and color posterization node |

| `oitPass` (`examples/jsm/tsl/display/OITPassNode.js`) | `oitPass` | `ThreeNodes` | done | Native weighted blended OIT accumulation and revealage composite |
| `ssgi` (`examples/jsm/tsl/display/SSGINode.js`) | `ssgi` | `ThreeNodes` | done | Native depth and normal aware screen-space bounce node |
| `sss` (`examples/jsm/tsl/display/SSSNode.js`) | `sss` | `ThreeNodes` | done | Native depth thickness subsurface scattering tint node |

| `LightProbeGridNode` (`examples/jsm/tsl/lighting/LightProbeGridNode.js`) | `LightProbeGridNode` | `ThreeHelpers` | done | Native grid node wrapper exposing priority and irradiance sampling |
| `TSWLightProbeGridNode` | `TSWLightProbeGridNode` | `ThreeObjC` | done | Objective-C facade for the light-probe grid node |

| `getItem`, `setItem` (`examples/jsm/inspector/Storage.js`) | `getItem`, `setItem` | `ThreeHelpers` | done | Native inspector state storage backed by user defaults |
| `formatBytes`, `splitCamelCase` (`examples/jsm/inspector/ui/utils.js`) | `formatBytes`, `splitCamelCase` | `ThreeHelpers` | done | Native byte formatting and camel-case splitting helpers |

| `ColladaDocument` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaDocument` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaAsset` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaAsset` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaLibrary` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaLibrary` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaAnimation` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaAnimation` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaAnimationSampler` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaAnimationSampler` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaAnimationChannel` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaAnimationChannel` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaAnimationClip` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaAnimationClip` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaController` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaController` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaSkin` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaSkin` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaJoints` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaJoints` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaVertexWeights` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaVertexWeights` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaVertexWeightInput` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaVertexWeightInput` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaImage` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaImage` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffect` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffect` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectProfileCommon` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectProfileCommon` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectSurface` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectSurface` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectSampler` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectSampler` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectTechnique` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectTechnique` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectParameters` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectParameters` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaParserEffectParameter` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaParserEffectParameter` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectTexture` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectTexture` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectTransparent` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectTransparent` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectParameterTexture` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectParameterTexture` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectTextureTechnique` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectTextureTechnique` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectExtraTechniqueBump` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectExtraTechniqueBump` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectExtraTechniqueBumpTexture` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectExtraTechniqueBumpTexture` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectExtra` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectExtra` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaEffectExtraTechnique` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaEffectExtraTechnique` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaMaterial` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaMaterial` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaCamera` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaCamera` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaCameraOptics` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaCameraOptics` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaCameraParameters` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaCameraParameters` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaLight` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaLight` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaLightParameters` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaLightParameters` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaGeometry` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaGeometry` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaParserSource` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaParserSource` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaGeometryPrimitive` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaGeometryPrimitive` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaPrimitiveInput` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaPrimitiveInput` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsJoint` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsJoint` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaJointLimits` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaJointLimits` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsModel` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsModel` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsLink` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsLink` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsAttachment` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsAttachment` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsTransformValue` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsTransformValue` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsTransform` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsTransform` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaPhysicsModel` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaPhysicsModel` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaPhysicsRigidBody` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaPhysicsRigidBody` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaKinematicsScene` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaKinematicsScene` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaBindJointAxis` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaBindJointAxis` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaNodeInstance` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaNodeInstance` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaTransformData` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaTransformData` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaParserNode` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaParserNode` | `ThreeLoaders` | done | Collada parser intermediate data type |
| `ColladaVisualScene` (`examples/jsm/loaders/collada/ColladaParser.js`) | `ColladaVisualScene` | `ThreeLoaders` | done | Collada parser intermediate data type |

| `ColladaInterpolationInfo` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaInterpolationInfo` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaAnimationComponent` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaAnimationComponent` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaMatrixKeyframe` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaMatrixKeyframe` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaSkinJoint` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaSkinJoint` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaSkinBuild` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaSkinBuild` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaControllerBuild` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaControllerBuild` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaGeometryBuild` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaGeometryBuild` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaTransformEntry` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaTransformEntry` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaBoneBuild` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaBoneBuild` | `ThreeLoaders` | done | Collada composer build type |
| `ColladaComposer` (`examples/jsm/loaders/collada/ColladaComposer.js`) | `ColladaComposer` | `ThreeLoaders` | done | Collada composer build type |

| `SpecType` (`examples/jsm/loaders/usd/USDAParser.js`) | `SpecType` | `ThreeLoaders` | done | USDA parser data type |
| `USDAObject` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDAObject` | `ThreeLoaders` | done | USDA parser data type |
| `USDATimeSamples` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDATimeSamples` | `ThreeLoaders` | done | USDA parser data type |
| `USDASpecFields` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDASpecFields` | `ThreeLoaders` | done | USDA parser data type |
| `USDASpec` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDASpec` | `ThreeLoaders` | done | USDA parser data type |
| `USDAParsedData` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDAParsedData` | `ThreeLoaders` | done | USDA parser data type |
| `USDAParser` (`examples/jsm/loaders/usd/USDAParser.js`) | `USDAParser` | `ThreeLoaders` | done | USDA parser data type |

| `USDCParser` (`examples/jsm/loaders/usd/USDCParser.js`) | `USDCParser` | `ThreeLoaders` | done | Binary USDC crate parser producing parsed spec data |

| `USDComposer` (`examples/jsm/loaders/usd/USDComposer.js`) | `USDComposer` | `ThreeLoaders` | done | USD scene composer for geometry, materials, cameras, lights, skeletons, and animation |

| `MaterialXArchiveURIResolver` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXArchiveURIResolver` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXNodeResolver` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXNodeResolver` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXInterfaceValidator` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXInterfaceValidator` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXUVSpaceFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXUVSpaceFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXTexcoordFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXTexcoordFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXGeomPropFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXGeomPropFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXTransformUVFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXTransformUVFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXHextileCoordFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXHextileCoordFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXHextileBlendFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXHextileBlendFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXMatrixInvertFunction` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXMatrixInvertFunction` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXCompileHandler` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXCompileHandler` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXLibraryNode` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXLibraryNode` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXCompileContext` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXCompileContext` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXTextureAddressModes` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXTextureAddressModes` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXScope` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXScope` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXNode` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXNode` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXNodeConverter` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXNodeConverter` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXParseOptions` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXParseOptions` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXParseResult` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXParseResult` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |
| `MaterialXDocument` (`examples/jsm/loaders/materialx/MaterialXDocument.js`) | `MaterialXDocument` | `ThreeLoaders` | done | MaterialX document parsing and node graph type |

| `MaterialXNodeLibrary` (`examples/jsm/loaders/materialx/MaterialXNodeLibrary.js`) | `MaterialXNodeLibrary` | `ThreeLoaders` | done | MaterialX node library converter registry and lookup table |

| `MtlXLibrary` (`examples/jsm/loaders/materialx/MaterialXNodeLibrary.js`) | `MtlXLibrary` | `ThreeLoaders` | done | MaterialX node library converter registry and lookup table |

| `createMaterialXCompileRegistry` (`examples/jsm/loaders/materialx/compile/MaterialXCompileRegistry.js`) | `createMaterialXCompileRegistry` | `ThreeLoaders` | done | MaterialX node compile registry factory and compiler entry point |

| `compileNodeFromRegistry` (`examples/jsm/loaders/materialx/compile/MaterialXCompileRegistry.js`) | `compileNodeFromRegistry` | `ThreeLoaders` | done | MaterialX node compile registry factory and compiler entry point |

| `mappedStandardSurfaceInputs` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `mappedStandardSurfaceInputs` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `mappedGltfPbrInputs` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `mappedGltfPbrInputs` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `mappedOpenPbrInputs` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `mappedOpenPbrInputs` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyStandardSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyStandardSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyStandardSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyStandardSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyGltfPbrSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyGltfPbrSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyGltfPbrSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyGltfPbrSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyOpenPbrSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyOpenPbrSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyOpenPbrSurface` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyOpenPbrSurface` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyDisplacement` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyDisplacement` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applyDisplacement` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applyDisplacement` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applySurfaceUnlit` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applySurfaceUnlit` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `applySurfaceUnlit` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `applySurfaceUnlit` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `MaterialXSurfaceApply` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `MaterialXSurfaceApply` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `MaterialXSurfaceMapper` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `MaterialXSurfaceMapper` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `category` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `category` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `apply` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `apply` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `MaterialXSurfaceMappings` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `MaterialXSurfaceMappings` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `surfaceMapperRegistry` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `surfaceMapperRegistry` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `getSurfaceMapper` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `getSurfaceMapper` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |
| `getSupportedSurfaceCategories` (`examples/jsm/loaders/materialx/MaterialXSurfaceMappings.js`) | `getSupportedSurfaceCategories` | `ThreeLoaders` | done | MaterialX surface mapping input set or mapper |

| `RaymarchingBoxSample` | `RaymarchingBoxSample` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `RaymarchingBoxNode` | `RaymarchingBoxNode` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `isCacheable` | `isCacheable` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `childNodes` | `childNodes` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `getNodeType` | `getNodeType` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `generate` | `generate` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `RaymarchingBox` | `RaymarchingBox` | `ThreeNodes` | done | Native TSL lighting, shadow, or raymarching helper |

| `DynamicLightsNode` | `DynamicLightsNode` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `Space` | `Space` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `setLights` | `setLights` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `getBuiltinLights` | `getBuiltinLights` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `update` | `update` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `dynamicLights` | `dynamicLights` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `ClusteredLightsNode` | `ClusteredLightsNode` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `updateSize` | `updateSize` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `updateLightsData` | `updateLightsData` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `getLightData` | `getLightData` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `getZSliceRange` | `getZSliceRange` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `getClusterLightIndex` | `getClusterLightIndex` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `getClusterLightCount` | `getClusterLightCount` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `makeShadingNode` | `makeShadingNode` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `updateBefore` | `updateBefore` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `disposeResources` | `disposeResources` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `clusteredLights` | `clusteredLights` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowNodeConfig` | `TileShadowNodeConfig` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowNodeOptions` | `TileShadowNodeOptions` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowTile` | `TileShadowTile` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowBounds` | `TileShadowBounds` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowEntry` | `TileShadowEntry` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowCoordNodes` | `TileShadowCoordNodes` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowRenderItem` | `TileShadowRenderItem` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowNode` | `TileShadowNode` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `generateTiles` | `generateTiles` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `updateLightDirection` | `updateLightDirection` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `initialize` | `initialize` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `setupShadowCoord` | `setupShadowCoord` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `makeShadowNode` | `makeShadowNode` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `setup` | `setup` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `makeRenderPlan` | `makeRenderPlan` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `disposeLightsAndNodes` | `disposeLightsAndNodes` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowNodeHelperError` | `TileShadowNodeHelperError` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `TileShadowNodeHelper` | `TileShadowNodeHelper` | `ThreeHelpers` | done | Native TSL lighting, shadow, or raymarching helper |

| `MaterialXLoader` (`examples/jsm/loaders/MaterialXLoader.js`) | `MaterialXLoader` | `ThreeLoaders` | done | MaterialX document and archive loader type |

| `MaterialXLoaderOptions` (`examples/jsm/loaders/MaterialXLoader.js`) | `MaterialXLoaderOptions` | `ThreeLoaders` | done | MaterialX document and archive loader type |

| `createValueSpan` (`examples/jsm/inspector/ui/utils.js`) | `createValueSpan` | `ThreeHelpers` | done | Native inspector text element helper |

| `getText` (`examples/jsm/inspector/ui/utils.js`) | `getText` | `ThreeHelpers` | done | Native inspector text element helper |

| `setText` (`examples/jsm/inspector/ui/utils.js`) | `setText` | `ThreeHelpers` | done | Native inspector text element helper |

| `splitPath` (`examples/jsm/inspector/ui/utils.js`) | `splitPath` | `ThreeHelpers` | done | Native inspector text element helper |

| `InspectorValueSpan` (`examples/jsm/inspector/ui/utils.js`) | `InspectorValueSpan` | `ThreeHelpers` | done | Native inspector text element helper |

| `CountingSort` (`examples/jsm/gpgpu/CountingSort.js`) | `CountingSort` | `ThreeLoaders` | done | Native CPU-backed GPGPU sort type |

| `BitonicSort` (`examples/jsm/gpgpu/BitonicSort.js`) | `BitonicSort` | `ThreeLoaders` | done | Native CPU-backed GPGPU sort type |

| `GPGPUComputeNode` (`examples/jsm/gpgpu/BitonicSort.js`) | `GPGPUComputeNode` | `ThreeLoaders` | done | Native CPU-backed GPGPU sort type |

| `TRIANGLE_STRIDE` (`examples/jsm/lighting/vxgi/*.js`) | `TRIANGLE_STRIDE` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIConeSample` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIConeSample` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIConeTracer` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIConeTracer` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIConeTracerOptions` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIConeTracerOptions` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIGatherResult` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIGatherResult` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIIrradianceOptions` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIIrradianceOptions` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIIrradianceSampler` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIIrradianceSampler` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGINode` (`examples/jsm/lighting/vxgi/*.js`) | `VXGINode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIPassTextureNode` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIPassTextureNode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGISample` (`examples/jsm/lighting/vxgi/*.js`) | `VXGISample` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGISceneCollectionOptions` (`examples/jsm/lighting/vxgi/*.js`) | `VXGISceneCollectionOptions` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGISolidVoxelOptions` (`examples/jsm/lighting/vxgi/*.js`) | `VXGISolidVoxelOptions` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGITexture3D` (`examples/jsm/lighting/vxgi/*.js`) | `VXGITexture3D` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGITriangleCollection` (`examples/jsm/lighting/vxgi/*.js`) | `VXGITriangleCollection` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `VXGIVolume` (`examples/jsm/lighting/vxgi/*.js`) | `VXGIVolume` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `callAsFunction` (`examples/jsm/lighting/vxgi/*.js`) | `callAsFunction` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `collectSceneTriangles` (`examples/jsm/lighting/vxgi/*.js`) | `collectSceneTriangles` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `computeSceneBounds` (`examples/jsm/lighting/vxgi/*.js`) | `computeSceneBounds` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `computeSolidVoxels` (`examples/jsm/lighting/vxgi/*.js`) | `computeSolidVoxels` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `coneCount` (`examples/jsm/lighting/vxgi/*.js`) | `coneCount` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `createConeTracer` (`examples/jsm/lighting/vxgi/*.js`) | `createConeTracer` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `directionalNode` (`examples/jsm/lighting/vxgi/*.js`) | `directionalNode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `evaluate` (`examples/jsm/lighting/vxgi/*.js`) | `evaluate` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `evaluateSample` (`examples/jsm/lighting/vxgi/*.js`) | `evaluateSample` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `gather` (`examples/jsm/lighting/vxgi/*.js`) | `gather` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `getAONode` (`examples/jsm/lighting/vxgi/*.js`) | `getAONode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `getGINode` (`examples/jsm/lighting/vxgi/*.js`) | `getGINode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `intersectVolume` (`examples/jsm/lighting/vxgi/*.js`) | `intersectVolume` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `isAO` (`examples/jsm/lighting/vxgi/*.js`) | `isAO` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `maxSteps` (`examples/jsm/lighting/vxgi/*.js`) | `maxSteps` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `node` (`examples/jsm/lighting/vxgi/*.js`) | `node` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `radianceNode` (`examples/jsm/lighting/vxgi/*.js`) | `radianceNode` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `sample` (`examples/jsm/lighting/vxgi/*.js`) | `sample` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `sampleDirectional` (`examples/jsm/lighting/vxgi/*.js`) | `sampleDirectional` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `sampleIrradiance` (`examples/jsm/lighting/vxgi/*.js`) | `sampleIrradiance` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `volume` (`examples/jsm/lighting/vxgi/*.js`) | `volume` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `vxgi` (`examples/jsm/lighting/vxgi/*.js`) | `vxgi` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |
| `vxgiIrradiance` (`examples/jsm/lighting/vxgi/*.js`) | `vxgiIrradiance` | `ThreeHelpers` | done | VXGI voxel global illumination type or entry point |

| `BrightnessModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `BrightnessModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `BrightnessParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `BrightnessParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ChannelMixer` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ChannelMixer` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorGrading` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorGrading` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorGradingOptions` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorGradingOptions` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorGradingParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorGradingParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorWheel` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorWheel` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorWheelModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorWheelModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ColorWheelValues` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorWheelValues` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ContrastModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ContrastModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ContrastParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ContrastParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `CurveEditor` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `CurveEditor` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `CurveEditorOptions` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `CurveEditorOptions` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `CurveSet` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `CurveSet` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `CurvesModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `CurvesModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `CurvesParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `CurvesParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `DEFAULT_PIPELINE_ORDER` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `DEFAULT_PIPELINE_ORDER` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ExposureHueModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ExposureHueModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ExposureHueParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ExposureHueParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ExposureModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ExposureModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ExposureParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ExposureParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `HSVColor` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `HSVColor` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `HueModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `HueModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `HueParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `HueParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ImportedCubeInfo` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ImportedCubeInfo` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ImportedCubeModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ImportedCubeModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ImportedCubeParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ImportedCubeParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `LUT3DStyle` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `LUT3DStyle` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `LUT_PRESETS` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `LUT_PRESETS` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `OutputModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `OutputModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `OutputParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `OutputParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `ParsedCube` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ParsedCube` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `RGBColor` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `RGBColor` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `RendererModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `RendererModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `RendererParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `RendererParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `SatVibranceModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `SatVibranceModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `SatVibranceParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `SatVibranceParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `SaturationModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `SaturationModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `SaturationParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `SaturationParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `VibranceModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `VibranceModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `VibranceParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `VibranceParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `WhiteBalanceModule` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `WhiteBalanceModule` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `WhiteBalanceParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `WhiteBalanceParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `addCard` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `addCard` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `addPoint` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `addPoint` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `applyColorTransform` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `applyColorTransform` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `applyLiveGrading` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `applyLiveGrading` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `cancelDrag` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `cancelDrag` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `createDefaultParams` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `createDefaultParams` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `deleteSelectedPoint` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `deleteSelectedPoint` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `deserialize` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `deserialize` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `encode` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `encode` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `endDrag` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `endDrag` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `evaluateSpline` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `evaluateSpline` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `exportCubeFormat` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `exportCubeFormat` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `exportCubeString` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `exportCubeString` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `exportFileName` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `exportFileName` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `exportLUTCanvas` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `exportLUTCanvas` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `exportLUTImage` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `exportLUTImage` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `generate3DLUTData` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `generate3DLUTData` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `getChannelColor` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `getChannelColor` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `getCurves` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `getCurves` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `handlePosition` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `handlePosition` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `hsvToRgb` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `hsvToRgb` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `id` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `id` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `mode` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `mode` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `moveSelectedPoint` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `moveSelectedPoint` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `notifyChange` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `notifyChange` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `onParameterChange` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `onParameterChange` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `parseCubeFormat` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `parseCubeFormat` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `removeCard` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `removeCard` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `rgbToHsv` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `rgbToHsv` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `sample3DLUT` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `sample3DLUT` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `save` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `save` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `serialize` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `serialize` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setActive` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setActive` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setChannel` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setChannel` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setCurves` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setCurves` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setFileName` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setFileName` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setSceneGradingEnabled` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setSceneGradingEnabled` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setValues` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setValues` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `setValuesFromPointer` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `setValuesFromPointer` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `title` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `title` | `ThreeHelpers` | done | Native inspector color grading math or module type |
| `toggleSceneGrading` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `toggleSceneGrading` | `ThreeHelpers` | done | Native inspector color grading math or module type |

| `ColorGradingParameters` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `ColorGradingParameters` | `ThreeHelpers` | done | Native inspector color grading settings container |

| `LUTParameters` (`examples/jsm/inspector/extensions/color-grading/*.js`) | `LUTParameters` | `ThreeHelpers` | done | Native inspector color grading settings container |

| `DetachedTabLayout` (`examples/jsm/inspector/ui/*.js`) | `DetachedTabLayout` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `DetachedWindow` (`examples/jsm/inspector/ui/*.js`) | `DetachedWindow` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `Graph` (`examples/jsm/inspector/ui/*.js`) | `Graph` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `GraphPoint` (`examples/jsm/inspector/ui/*.js`) | `GraphPoint` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorClassList` (`examples/jsm/inspector/ui/*.js`) | `InspectorClassList` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorColorValue` (`examples/jsm/inspector/ui/*.js`) | `InspectorColorValue` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorElement` (`examples/jsm/inspector/ui/*.js`) | `InspectorElement` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorEvent` (`examples/jsm/inspector/ui/*.js`) | `InspectorEvent` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorInfoIcon` (`examples/jsm/inspector/ui/*.js`) | `InspectorInfoIcon` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `InspectorStyleDeclaration` (`examples/jsm/inspector/ui/*.js`) | `InspectorStyleDeclaration` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `Item` (`examples/jsm/inspector/ui/*.js`) | `Item` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `List` (`examples/jsm/inspector/ui/*.js`) | `List` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `Profiler` (`examples/jsm/inspector/ui/*.js`) | `Profiler` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ProfilerEvent` (`examples/jsm/inspector/ui/*.js`) | `ProfilerEvent` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ProfilerOptions` (`examples/jsm/inspector/ui/*.js`) | `ProfilerOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ResolvedColor` (`examples/jsm/inspector/ui/*.js`) | `ResolvedColor` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `Style` (`examples/jsm/inspector/ui/*.js`) | `Style` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `Tab` (`examples/jsm/inspector/ui/*.js`) | `Tab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `TabOptions` (`examples/jsm/inspector/ui/*.js`) | `TabOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueButton` (`examples/jsm/inspector/ui/*.js`) | `ValueButton` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueButtonOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueButtonOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueCheckbox` (`examples/jsm/inspector/ui/*.js`) | `ValueCheckbox` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueCheckboxOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueCheckboxOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueColor` (`examples/jsm/inspector/ui/*.js`) | `ValueColor` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueColorOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueColorOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueNumber` (`examples/jsm/inspector/ui/*.js`) | `ValueNumber` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueNumberOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueNumberOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueSelect` (`examples/jsm/inspector/ui/*.js`) | `ValueSelect` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueSelectConfiguration` (`examples/jsm/inspector/ui/*.js`) | `ValueSelectConfiguration` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueSelectOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueSelectOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueSlider` (`examples/jsm/inspector/ui/*.js`) | `ValueSlider` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueSliderOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueSliderOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueString` (`examples/jsm/inspector/ui/*.js`) | `ValueString` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `ValueStringOptions` (`examples/jsm/inspector/ui/*.js`) | `ValueStringOptions` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `addBuiltinTab` (`examples/jsm/inspector/ui/*.js`) | `addBuiltinTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `addEventListener` (`examples/jsm/inspector/ui/*.js`) | `addEventListener` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `addLine` (`examples/jsm/inspector/ui/*.js`) | `addLine` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `addTab` (`examples/jsm/inspector/ui/*.js`) | `addTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `all` (`examples/jsm/inspector/ui/*.js`) | `all` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `appendChild` (`examples/jsm/inspector/ui/*.js`) | `appendChild` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `bringWindowToFront` (`examples/jsm/inspector/ui/*.js`) | `bringWindowToFront` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `builtinTabsContainer` (`examples/jsm/inspector/ui/*.js`) | `builtinTabsContainer` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `button` (`examples/jsm/inspector/ui/*.js`) | `button` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `checkHeaderScroll` (`examples/jsm/inspector/ui/*.js`) | `checkHeaderScroll` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `checkbox` (`examples/jsm/inspector/ui/*.js`) | `checkbox` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `classList` (`examples/jsm/inspector/ui/*.js`) | `classList` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `click` (`examples/jsm/inspector/ui/*.js`) | `click` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `close` (`examples/jsm/inspector/ui/*.js`) | `close` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `colorInput` (`examples/jsm/inspector/ui/*.js`) | `colorInput` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `commitInput` (`examples/jsm/inspector/ui/*.js`) | `commitInput` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `constrainWindowToBounds` (`examples/jsm/inspector/ui/*.js`) | `constrainWindowToBounds` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `contains` (`examples/jsm/inspector/ui/*.js`) | `contains` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `content` (`examples/jsm/inspector/ui/*.js`) | `content` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `contentWrapper` (`examples/jsm/inspector/ui/*.js`) | `contentWrapper` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `controls` (`examples/jsm/inspector/ui/*.js`) | `controls` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `createDetachedWindow` (`examples/jsm/inspector/ui/*.js`) | `createDetachedWindow` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `createPreviewWindow` (`examples/jsm/inspector/ui/*.js`) | `createPreviewWindow` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `debounce` (`examples/jsm/inspector/ui/*.js`) | `debounce` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `detachTab` (`examples/jsm/inspector/ui/*.js`) | `detachTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `detectMobile` (`examples/jsm/inspector/ui/*.js`) | `detectMobile` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `dispatchChange` (`examples/jsm/inspector/ui/*.js`) | `dispatchChange` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `dispatchEvent` (`examples/jsm/inspector/ui/*.js`) | `dispatchEvent` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `domElement` (`examples/jsm/inspector/ui/*.js`) | `domElement` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `draw` (`examples/jsm/inspector/ui/*.js`) | `draw` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `floatingBtn` (`examples/jsm/inspector/ui/*.js`) | `floatingBtn` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `getAttribute` (`examples/jsm/inspector/ui/*.js`) | `getAttribute` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `getColor` (`examples/jsm/inspector/ui/*.js`) | `getColor` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `getPropertyValue` (`examples/jsm/inspector/ui/*.js`) | `getPropertyValue` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `getSize` (`examples/jsm/inspector/ui/*.js`) | `getSize` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `getValue` (`examples/jsm/inspector/ui/*.js`) | `getValue` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `handleDragEnd` (`examples/jsm/inspector/ui/*.js`) | `handleDragEnd` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `handleDragMove` (`examples/jsm/inspector/ui/*.js`) | `handleDragMove` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `handleOrientationChange` (`examples/jsm/inspector/ui/*.js`) | `handleOrientationChange` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `handlePointerDownOutside` (`examples/jsm/inspector/ui/*.js`) | `handlePointerDownOutside` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `header` (`examples/jsm/inspector/ui/*.js`) | `header` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `headerRow` (`examples/jsm/inspector/ui/*.js`) | `headerRow` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `headers` (`examples/jsm/inspector/ui/*.js`) | `headers` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `hide` (`examples/jsm/inspector/ui/*.js`) | `hide` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `hideBtn` (`examples/jsm/inspector/ui/*.js`) | `hideBtn` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `hideBuiltin` (`examples/jsm/inspector/ui/*.js`) | `hideBuiltin` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `hideTooltip` (`examples/jsm/inspector/ui/*.js`) | `hideTooltip` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `info` (`examples/jsm/inspector/ui/*.js`) | `info` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `input` (`examples/jsm/inspector/ui/*.js`) | `input` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `insertBefore` (`examples/jsm/inspector/ui/*.js`) | `insertBefore` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `isVertical` (`examples/jsm/inspector/ui/*.js`) | `isVertical` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `itemRow` (`examples/jsm/inspector/ui/*.js`) | `itemRow` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `label` (`examples/jsm/inspector/ui/*.js`) | `label` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `loadLayout` (`examples/jsm/inspector/ui/*.js`) | `loadLayout` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `maximizeBtn` (`examples/jsm/inspector/ui/*.js`) | `maximizeBtn` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `miniPanel` (`examples/jsm/inspector/ui/*.js`) | `miniPanel` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `nonce` (`examples/jsm/inspector/ui/*.js`) | `nonce` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `notifyLayoutChange` (`examples/jsm/inspector/ui/*.js`) | `notifyLayoutChange` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `numberInput` (`examples/jsm/inspector/ui/*.js`) | `numberInput` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `onChange` (`examples/jsm/inspector/ui/*.js`) | `onChange` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `onItemClick` (`examples/jsm/inspector/ui/*.js`) | `onItemClick` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `options` (`examples/jsm/inspector/ui/*.js`) | `options` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `panel` (`examples/jsm/inspector/ui/*.js`) | `panel` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `prepend` (`examples/jsm/inspector/ui/*.js`) | `prepend` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `preventDefault` (`examples/jsm/inspector/ui/*.js`) | `preventDefault` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `querySelector` (`examples/jsm/inspector/ui/*.js`) | `querySelector` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `querySelectorAll` (`examples/jsm/inspector/ui/*.js`) | `querySelectorAll` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `reattachTab` (`examples/jsm/inspector/ui/*.js`) | `reattachTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `removeChild` (`examples/jsm/inspector/ui/*.js`) | `removeChild` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `removeEventListener` (`examples/jsm/inspector/ui/*.js`) | `removeEventListener` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `removeProperty` (`examples/jsm/inspector/ui/*.js`) | `removeProperty` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `removeTab` (`examples/jsm/inspector/ui/*.js`) | `removeTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `resetLimit` (`examples/jsm/inspector/ui/*.js`) | `resetLimit` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `resize` (`examples/jsm/inspector/ui/*.js`) | `resize` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `resolveColor` (`examples/jsm/inspector/ui/*.js`) | `resolveColor` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `restoreDetachedTabs` (`examples/jsm/inspector/ui/*.js`) | `restoreDetachedTabs` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `saveLayout` (`examples/jsm/inspector/ui/*.js`) | `saveLayout` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `set` (`examples/jsm/inspector/ui/*.js`) | `set` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setActiveTab` (`examples/jsm/inspector/ui/*.js`) | `setActiveTab` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setAttribute` (`examples/jsm/inspector/ui/*.js`) | `setAttribute` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setCollapsible` (`examples/jsm/inspector/ui/*.js`) | `setCollapsible` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setGridStyle` (`examples/jsm/inspector/ui/*.js`) | `setGridStyle` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setHorizontalAlign` (`examples/jsm/inspector/ui/*.js`) | `setHorizontalAlign` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setPosition` (`examples/jsm/inspector/ui/*.js`) | `setPosition` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setProperty` (`examples/jsm/inspector/ui/*.js`) | `setProperty` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setVerticalAlign` (`examples/jsm/inspector/ui/*.js`) | `setVerticalAlign` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setViewMode` (`examples/jsm/inspector/ui/*.js`) | `setViewMode` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupDetachedWindowDrag` (`examples/jsm/inspector/ui/*.js`) | `setupDetachedWindowDrag` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupDetachedWindowResize` (`examples/jsm/inspector/ui/*.js`) | `setupDetachedWindowResize` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupOrientationListener` (`examples/jsm/inspector/ui/*.js`) | `setupOrientationListener` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupResizing` (`examples/jsm/inspector/ui/*.js`) | `setupResizing` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupShell` (`examples/jsm/inspector/ui/*.js`) | `setupShell` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupTabDragAndDrop` (`examples/jsm/inspector/ui/*.js`) | `setupTabDragAndDrop` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `setupWindowResizeListener` (`examples/jsm/inspector/ui/*.js`) | `setupWindowResizeListener` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `show` (`examples/jsm/inspector/ui/*.js`) | `show` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `showBuiltin` (`examples/jsm/inspector/ui/*.js`) | `showBuiltin` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `showTooltip` (`examples/jsm/inspector/ui/*.js`) | `showTooltip` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `slider` (`examples/jsm/inspector/ui/*.js`) | `slider` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `step` (`examples/jsm/inspector/ui/*.js`) | `step` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `stopPropagation` (`examples/jsm/inspector/ui/*.js`) | `stopPropagation` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `tabsContainer` (`examples/jsm/inspector/ui/*.js`) | `tabsContainer` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `tagName` (`examples/jsm/inspector/ui/*.js`) | `tagName` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `toggle` (`examples/jsm/inspector/ui/*.js`) | `toggle` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `toggleButton` (`examples/jsm/inspector/ui/*.js`) | `toggleButton` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `toggleClicked` (`examples/jsm/inspector/ui/*.js`) | `toggleClicked` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `toggleGraph` (`examples/jsm/inspector/ui/*.js`) | `toggleGraph` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `toggleMaximize` (`examples/jsm/inspector/ui/*.js`) | `toggleMaximize` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `togglePanel` (`examples/jsm/inspector/ui/*.js`) | `togglePanel` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `togglePosition` (`examples/jsm/inspector/ui/*.js`) | `togglePosition` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `tooltipText` (`examples/jsm/inspector/ui/*.js`) | `tooltipText` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `updatePanelSize` (`examples/jsm/inspector/ui/*.js`) | `updatePanelSize` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `updateToggler` (`examples/jsm/inspector/ui/*.js`) | `updateToggler` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `updateViewport` (`examples/jsm/inspector/ui/*.js`) | `updateViewport` | `ThreeHelpers` | done | Native inspector UI model or control type |
| `updateWidgetPosition` (`examples/jsm/inspector/ui/*.js`) | `updateWidgetPosition` | `ThreeHelpers` | done | Native inspector UI model or control type |

| `ProfilerInspectorHost` (`examples/jsm/inspector/ui/Profiler.js`) | `ProfilerInspectorHost` | `ThreeHelpers` | done | Native inspector profiler host protocol |

| `ComputeStats` (`examples/jsm/inspector/*.js`) | `ComputeStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `Console` (`examples/jsm/inspector/*.js`) | `Console` | `ThreeHelpers` | done | Native inspector UI core type |
| `Inspector` (`examples/jsm/inspector/*.js`) | `Inspector` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorCanvasTarget` (`examples/jsm/inspector/*.js`) | `InspectorCanvasTarget` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorCycle` (`examples/jsm/inspector/*.js`) | `InspectorCycle` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorDisplayCycle` (`examples/jsm/inspector/*.js`) | `InspectorDisplayCycle` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorExtension` (`examples/jsm/inspector/*.js`) | `InspectorExtension` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorExtensionDescriptor` (`examples/jsm/inspector/*.js`) | `InspectorExtensionDescriptor` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorFrame` (`examples/jsm/inspector/*.js`) | `InspectorFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorMemoryInfo` (`examples/jsm/inspector/*.js`) | `InspectorMemoryInfo` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorNodeFrame` (`examples/jsm/inspector/*.js`) | `InspectorNodeFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorOptions` (`examples/jsm/inspector/*.js`) | `InspectorOptions` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorRendererSource` (`examples/jsm/inspector/*.js`) | `InspectorRendererSource` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorStackTrace` (`examples/jsm/inspector/*.js`) | `InspectorStackTrace` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorStatsContainer` (`examples/jsm/inspector/*.js`) | `InspectorStatsContainer` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorStatsData` (`examples/jsm/inspector/*.js`) | `InspectorStatsData` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorTabController` (`examples/jsm/inspector/*.js`) | `InspectorTabController` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorTimestampQuery` (`examples/jsm/inspector/*.js`) | `InspectorTimestampQuery` | `ThreeHelpers` | done | Native inspector UI core type |
| `InspectorWindowEvents` (`examples/jsm/inspector/*.js`) | `InspectorWindowEvents` | `ThreeHelpers` | done | Native inspector UI core type |
| `Memory` (`examples/jsm/inspector/*.js`) | `Memory` | `ThreeHelpers` | done | Native inspector UI core type |
| `ObjectStats` (`examples/jsm/inspector/*.js`) | `ObjectStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `ParameterEditor` (`examples/jsm/inspector/*.js`) | `ParameterEditor` | `ThreeHelpers` | done | Native inspector UI core type |
| `ParameterRecord` (`examples/jsm/inspector/*.js`) | `ParameterRecord` | `ThreeHelpers` | done | Native inspector UI core type |
| `ParametersGroup` (`examples/jsm/inspector/*.js`) | `ParametersGroup` | `ThreeHelpers` | done | Native inspector UI core type |
| `ParametersOptions` (`examples/jsm/inspector/*.js`) | `ParametersOptions` | `ThreeHelpers` | done | Native inspector UI core type |
| `Performance` (`examples/jsm/inspector/*.js`) | `Performance` | `ThreeHelpers` | done | Native inspector UI core type |
| `RenderStats` (`examples/jsm/inspector/*.js`) | `RenderStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `Settings` (`examples/jsm/inspector/*.js`) | `Settings` | `ThreeHelpers` | done | Native inspector UI core type |
| `Timeline` (`examples/jsm/inspector/*.js`) | `Timeline` | `ThreeHelpers` | done | Native inspector UI core type |
| `TimelineCall` (`examples/jsm/inspector/*.js`) | `TimelineCall` | `ThreeHelpers` | done | Native inspector UI core type |
| `TimelineFrame` (`examples/jsm/inspector/*.js`) | `TimelineFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `Viewer` (`examples/jsm/inspector/*.js`) | `Viewer` | `ThreeHelpers` | done | Native inspector UI core type |
| `ViewerCanvasData` (`examples/jsm/inspector/*.js`) | `ViewerCanvasData` | `ThreeHelpers` | done | Native inspector UI core type |
| `addBoolean` (`examples/jsm/inspector/*.js`) | `addBoolean` | `ThreeHelpers` | done | Native inspector UI core type |
| `addButton` (`examples/jsm/inspector/*.js`) | `addButton` | `ThreeHelpers` | done | Native inspector UI core type |
| `addColor` (`examples/jsm/inspector/*.js`) | `addColor` | `ThreeHelpers` | done | Native inspector UI core type |
| `addColorValue` (`examples/jsm/inspector/*.js`) | `addColorValue` | `ThreeHelpers` | done | Native inspector UI core type |
| `addFolder` (`examples/jsm/inspector/*.js`) | `addFolder` | `ThreeHelpers` | done | Native inspector UI core type |
| `addFrame` (`examples/jsm/inspector/*.js`) | `addFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `addMessage` (`examples/jsm/inspector/*.js`) | `addMessage` | `ThreeHelpers` | done | Native inspector UI core type |
| `addNodeItem` (`examples/jsm/inspector/*.js`) | `addNodeItem` | `ThreeHelpers` | done | Native inspector UI core type |
| `addNotInUse` (`examples/jsm/inspector/*.js`) | `addNotInUse` | `ThreeHelpers` | done | Native inspector UI core type |
| `addNumber` (`examples/jsm/inspector/*.js`) | `addNumber` | `ThreeHelpers` | done | Native inspector UI core type |
| `addSelect` (`examples/jsm/inspector/*.js`) | `addSelect` | `ThreeHelpers` | done | Native inspector UI core type |
| `addSlider` (`examples/jsm/inspector/*.js`) | `addSlider` | `ThreeHelpers` | done | Native inspector UI core type |
| `addString` (`examples/jsm/inspector/*.js`) | `addString` | `ThreeHelpers` | done | Native inspector UI core type |
| `applyFilters` (`examples/jsm/inspector/*.js`) | `applyFilters` | `ThreeHelpers` | done | Native inspector UI core type |
| `attributes` (`examples/jsm/inspector/*.js`) | `attributes` | `ThreeHelpers` | done | Native inspector UI core type |
| `awaitNextFrame` (`examples/jsm/inspector/*.js`) | `awaitNextFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `backBtn` (`examples/jsm/inspector/*.js`) | `backBtn` | `ThreeHelpers` | done | Native inspector UI core type |
| `buildHeader` (`examples/jsm/inspector/*.js`) | `buildHeader` | `ThreeHelpers` | done | Native inspector UI core type |
| `buildUI` (`examples/jsm/inspector/*.js`) | `buildUI` | `ThreeHelpers` | done | Native inspector UI core type |
| `canvasTarget` (`examples/jsm/inspector/*.js`) | `canvasTarget` | `ThreeHelpers` | done | Native inspector UI core type |
| `cid` (`examples/jsm/inspector/*.js`) | `cid` | `ThreeHelpers` | done | Native inspector UI core type |
| `clearActiveBlocks` (`examples/jsm/inspector/*.js`) | `clearActiveBlocks` | `ThreeHelpers` | done | Native inspector UI core type |
| `clearButton` (`examples/jsm/inspector/*.js`) | `clearButton` | `ThreeHelpers` | done | Native inspector UI core type |
| `clearUnread` (`examples/jsm/inspector/*.js`) | `clearUnread` | `ThreeHelpers` | done | Native inspector UI core type |
| `computeNode` (`examples/jsm/inspector/*.js`) | `computeNode` | `ThreeHelpers` | done | Native inspector UI core type |
| `console` (`examples/jsm/inspector/*.js`) | `console` | `ThreeHelpers` | done | Native inspector UI core type |
| `control` (`examples/jsm/inspector/*.js`) | `control` | `ThreeHelpers` | done | Native inspector UI core type |
| `copyAll` (`examples/jsm/inspector/*.js`) | `copyAll` | `ThreeHelpers` | done | Native inspector UI core type |
| `createBlock` (`examples/jsm/inspector/*.js`) | `createBlock` | `ThreeHelpers` | done | Native inspector UI core type |
| `createGroup` (`examples/jsm/inspector/*.js`) | `createGroup` | `ThreeHelpers` | done | Native inspector UI core type |
| `createParameters` (`examples/jsm/inspector/*.js`) | `createParameters` | `ThreeHelpers` | done | Native inspector UI core type |
| `editor` (`examples/jsm/inspector/*.js`) | `editor` | `ThreeHelpers` | done | Native inspector UI core type |
| `exportButton` (`examples/jsm/inspector/*.js`) | `exportButton` | `ThreeHelpers` | done | Native inspector UI core type |
| `exportData` (`examples/jsm/inspector/*.js`) | `exportData` | `ThreeHelpers` | done | Native inspector UI core type |
| `filterInput` (`examples/jsm/inspector/*.js`) | `filterInput` | `ThreeHelpers` | done | Native inspector UI core type |
| `forwardEvent` (`examples/jsm/inspector/*.js`) | `forwardEvent` | `ThreeHelpers` | done | Native inspector UI core type |
| `frameId` (`examples/jsm/inspector/*.js`) | `frameId` | `ThreeHelpers` | done | Native inspector UI core type |
| `frameInfo` (`examples/jsm/inspector/*.js`) | `frameInfo` | `ThreeHelpers` | done | Native inspector UI core type |
| `frameStats` (`examples/jsm/inspector/*.js`) | `frameStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `frames` (`examples/jsm/inspector/*.js`) | `frames` | `ThreeHelpers` | done | Native inspector UI core type |
| `fullViewerContainer` (`examples/jsm/inspector/*.js`) | `fullViewerContainer` | `ThreeHelpers` | done | Native inspector UI core type |
| `geometries` (`examples/jsm/inspector/*.js`) | `geometries` | `ThreeHelpers` | done | Native inspector UI core type |
| `getAverageDeltaTime` (`examples/jsm/inspector/*.js`) | `getAverageDeltaTime` | `ThreeHelpers` | done | Native inspector UI core type |
| `getCanvasDataByNode` (`examples/jsm/inspector/*.js`) | `getCanvasDataByNode` | `ThreeHelpers` | done | Native inspector UI core type |
| `getColorForCall` (`examples/jsm/inspector/*.js`) | `getColorForCall` | `ThreeHelpers` | done | Native inspector UI core type |
| `getColorForMethod` (`examples/jsm/inspector/*.js`) | `getColorForMethod` | `ThreeHelpers` | done | Native inspector UI core type |
| `getDrawingBufferSize` (`examples/jsm/inspector/*.js`) | `getDrawingBufferSize` | `ThreeHelpers` | done | Native inspector UI core type |
| `getError` (`examples/jsm/inspector/*.js`) | `getError` | `ThreeHelpers` | done | Native inspector UI core type |
| `getFolder` (`examples/jsm/inspector/*.js`) | `getFolder` | `ThreeHelpers` | done | Native inspector UI core type |
| `getFrame` (`examples/jsm/inspector/*.js`) | `getFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `getFrameById` (`examples/jsm/inspector/*.js`) | `getFrameById` | `ThreeHelpers` | done | Native inspector UI core type |
| `getIcon` (`examples/jsm/inspector/*.js`) | `getIcon` | `ThreeHelpers` | done | Native inspector UI core type |
| `getNodes` (`examples/jsm/inspector/*.js`) | `getNodes` | `ThreeHelpers` | done | Native inspector UI core type |
| `getParent` (`examples/jsm/inspector/*.js`) | `getParent` | `ThreeHelpers` | done | Native inspector UI core type |
| `getPrimaryPass` (`examples/jsm/inspector/*.js`) | `getPrimaryPass` | `ThreeHelpers` | done | Native inspector UI core type |
| `getRenderTarget` (`examples/jsm/inspector/*.js`) | `getRenderTarget` | `ThreeHelpers` | done | Native inspector UI core type |
| `getStatsData` (`examples/jsm/inspector/*.js`) | `getStatsData` | `ThreeHelpers` | done | Native inspector UI core type |
| `getTimestamp` (`examples/jsm/inspector/*.js`) | `getTimestamp` | `ThreeHelpers` | done | Native inspector UI core type |
| `getTimestampFrames` (`examples/jsm/inspector/*.js`) | `getTimestampFrames` | `ThreeHelpers` | done | Native inspector UI core type |
| `getVisible` (`examples/jsm/inspector/*.js`) | `getVisible` | `ThreeHelpers` | done | Native inspector UI core type |
| `graph` (`examples/jsm/inspector/*.js`) | `graph` | `ThreeHelpers` | done | Native inspector UI core type |
| `graphFpsCounter` (`examples/jsm/inspector/*.js`) | `graphFpsCounter` | `ThreeHelpers` | done | Native inspector UI core type |
| `graphSlider` (`examples/jsm/inspector/*.js`) | `graphSlider` | `ThreeHelpers` | done | Native inspector UI core type |
| `graphStats` (`examples/jsm/inspector/*.js`) | `graphStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `hasInitialized` (`examples/jsm/inspector/*.js`) | `hasInitialized` | `ThreeHelpers` | done | Native inspector UI core type |
| `hasTimestampQuery` (`examples/jsm/inspector/*.js`) | `hasTimestampQuery` | `ThreeHelpers` | done | Native inspector UI core type |
| `hoverIndicator` (`examples/jsm/inspector/*.js`) | `hoverIndicator` | `ThreeHelpers` | done | Native inspector UI core type |
| `indexAttributes` (`examples/jsm/inspector/*.js`) | `indexAttributes` | `ThreeHelpers` | done | Native inspector UI core type |
| `indirectStorageAttributes` (`examples/jsm/inspector/*.js`) | `indirectStorageAttributes` | `ThreeHelpers` | done | Native inspector UI core type |
| `invalidate` (`examples/jsm/inspector/*.js`) | `invalidate` | `ThreeHelpers` | done | Native inspector UI core type |
| `isRendererInspector` (`examples/jsm/inspector/*.js`) | `isRendererInspector` | `ThreeHelpers` | done | Native inspector UI core type |
| `isStackTrace` (`examples/jsm/inspector/*.js`) | `isStackTrace` | `ThreeHelpers` | done | Native inspector UI core type |
| `key` (`examples/jsm/inspector/*.js`) | `key` | `ThreeHelpers` | done | Native inspector UI core type |
| `listen` (`examples/jsm/inspector/*.js`) | `listen` | `ThreeHelpers` | done | Native inspector UI core type |
| `logContainer` (`examples/jsm/inspector/*.js`) | `logContainer` | `ThreeHelpers` | done | Native inspector UI core type |
| `memory` (`examples/jsm/inspector/*.js`) | `memory` | `ThreeHelpers` | done | Native inspector UI core type |
| `memoryStats` (`examples/jsm/inspector/*.js`) | `memoryStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `miscellaneous` (`examples/jsm/inspector/*.js`) | `miscellaneous` | `ThreeHelpers` | done | Native inspector UI core type |
| `nodeList` (`examples/jsm/inspector/*.js`) | `nodeList` | `ThreeHelpers` | done | Native inspector UI core type |
| `nodes` (`examples/jsm/inspector/*.js`) | `nodes` | `ThreeHelpers` | done | Native inspector UI core type |
| `object` (`examples/jsm/inspector/*.js`) | `object` | `ThreeHelpers` | done | Native inspector UI core type |
| `onExtension` (`examples/jsm/inspector/*.js`) | `onExtension` | `ThreeHelpers` | done | Native inspector UI core type |
| `paramList` (`examples/jsm/inspector/*.js`) | `paramList` | `ThreeHelpers` | done | Native inspector UI core type |
| `parameters` (`examples/jsm/inspector/*.js`) | `parameters` | `ThreeHelpers` | done | Native inspector UI core type |
| `performOverdraw` (`examples/jsm/inspector/*.js`) | `performOverdraw` | `ThreeHelpers` | done | Native inspector UI core type |
| `performance` (`examples/jsm/inspector/*.js`) | `performance` | `ThreeHelpers` | done | Native inspector UI core type |
| `playhead` (`examples/jsm/inspector/*.js`) | `playhead` | `ThreeHelpers` | done | Native inspector UI core type |
| `profiler` (`examples/jsm/inspector/*.js`) | `profiler` | `ThreeHelpers` | done | Native inspector UI core type |
| `programs` (`examples/jsm/inspector/*.js`) | `programs` | `ThreeHelpers` | done | Native inspector UI core type |
| `readbackBuffers` (`examples/jsm/inspector/*.js`) | `readbackBuffers` | `ThreeHelpers` | done | Native inspector UI core type |
| `recordButton` (`examples/jsm/inspector/*.js`) | `recordButton` | `ThreeHelpers` | done | Native inspector UI core type |
| `recordRefreshButton` (`examples/jsm/inspector/*.js`) | `recordRefreshButton` | `ThreeHelpers` | done | Native inspector UI core type |
| `registerExtension` (`examples/jsm/inspector/*.js`) | `registerExtension` | `ThreeHelpers` | done | Native inspector UI core type |
| `renderSlider` (`examples/jsm/inspector/*.js`) | `renderSlider` | `ThreeHelpers` | done | Native inspector UI core type |
| `renderTargets` (`examples/jsm/inspector/*.js`) | `renderTargets` | `ThreeHelpers` | done | Native inspector UI core type |
| `renderTimelineTrack` (`examples/jsm/inspector/*.js`) | `renderTimelineTrack` | `ThreeHelpers` | done | Native inspector UI core type |
| `resolveConsole` (`examples/jsm/inspector/*.js`) | `resolveConsole` | `ThreeHelpers` | done | Native inspector UI core type |
| `resolveConsoleOnce` (`examples/jsm/inspector/*.js`) | `resolveConsoleOnce` | `ThreeHelpers` | done | Native inspector UI core type |
| `resolveStats` (`examples/jsm/inspector/*.js`) | `resolveStats` | `ThreeHelpers` | done | Native inspector UI core type |
| `resolveTimestamp` (`examples/jsm/inspector/*.js`) | `resolveTimestamp` | `ThreeHelpers` | done | Native inspector UI core type |
| `resolveTimestampsAsync` (`examples/jsm/inspector/*.js`) | `resolveTimestampsAsync` | `ThreeHelpers` | done | Native inspector UI core type |
| `saveLastView` (`examples/jsm/inspector/*.js`) | `saveLastView` | `ThreeHelpers` | done | Native inspector UI core type |
| `scrollWrapper` (`examples/jsm/inspector/*.js`) | `scrollWrapper` | `ThreeHelpers` | done | Native inspector UI core type |
| `selectFrame` (`examples/jsm/inspector/*.js`) | `selectFrame` | `ThreeHelpers` | done | Native inspector UI core type |
| `setActiveExtension` (`examples/jsm/inspector/*.js`) | `setActiveExtension` | `ThreeHelpers` | done | Native inspector UI core type |
| `setRenderer` (`examples/jsm/inspector/*.js`) | `setRenderer` | `ThreeHelpers` | done | Native inspector UI core type |
| `setVisible` (`examples/jsm/inspector/*.js`) | `setVisible` | `ThreeHelpers` | done | Native inspector UI core type |
| `settings` (`examples/jsm/inspector/*.js`) | `settings` | `ThreeHelpers` | done | Native inspector UI core type |
| `setupEventForwarding` (`examples/jsm/inspector/*.js`) | `setupEventForwarding` | `ThreeHelpers` | done | Native inspector UI core type |
| `showListView` (`examples/jsm/inspector/*.js`) | `showListView` | `ThreeHelpers` | done | Native inspector UI core type |
| `showNodeView` (`examples/jsm/inspector/*.js`) | `showNodeView` | `ThreeHelpers` | done | Native inspector UI core type |
| `startRecording` (`examples/jsm/inspector/*.js`) | `startRecording` | `ThreeHelpers` | done | Native inspector UI core type |
| `startSplitMode` (`examples/jsm/inspector/*.js`) | `startSplitMode` | `ThreeHelpers` | done | Native inspector UI core type |
| `startTime` (`examples/jsm/inspector/*.js`) | `startTime` | `ThreeHelpers` | done | Native inspector UI core type |
| `stopListening` (`examples/jsm/inspector/*.js`) | `stopListening` | `ThreeHelpers` | done | Native inspector UI core type |
| `stopRecording` (`examples/jsm/inspector/*.js`) | `stopRecording` | `ThreeHelpers` | done | Native inspector UI core type |
| `stopSplitMode` (`examples/jsm/inspector/*.js`) | `stopSplitMode` | `ThreeHelpers` | done | Native inspector UI core type |
| `storageAttributes` (`examples/jsm/inspector/*.js`) | `storageAttributes` | `ThreeHelpers` | done | Native inspector UI core type |
| `subItem` (`examples/jsm/inspector/*.js`) | `subItem` | `ThreeHelpers` | done | Native inspector UI core type |
| `tabBadgeContainer` (`examples/jsm/inspector/*.js`) | `tabBadgeContainer` | `ThreeHelpers` | done | Native inspector UI core type |
| `tabErrorBadge` (`examples/jsm/inspector/*.js`) | `tabErrorBadge` | `ThreeHelpers` | done | Native inspector UI core type |
| `tabWarnBadge` (`examples/jsm/inspector/*.js`) | `tabWarnBadge` | `ThreeHelpers` | done | Native inspector UI core type |
| `text` (`examples/jsm/inspector/*.js`) | `text` | `ThreeHelpers` | done | Native inspector UI core type |
| `textures` (`examples/jsm/inspector/*.js`) | `textures` | `ThreeHelpers` | done | Native inspector UI core type |
| `timeline` (`examples/jsm/inspector/*.js`) | `timeline` | `ThreeHelpers` | done | Native inspector UI core type |
| `timelineContent` (`examples/jsm/inspector/*.js`) | `timelineContent` | `ThreeHelpers` | done | Native inspector UI core type |
| `toggleRecording` (`examples/jsm/inspector/*.js`) | `toggleRecording` | `ThreeHelpers` | done | Native inspector UI core type |
| `uid` (`examples/jsm/inspector/*.js`) | `uid` | `ThreeHelpers` | done | Native inspector UI core type |
| `uniformBuffers` (`examples/jsm/inspector/*.js`) | `uniformBuffers` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateBadges` (`examples/jsm/inspector/*.js`) | `updateBadges` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateCycle` (`examples/jsm/inspector/*.js`) | `updateCycle` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateGraph` (`examples/jsm/inspector/*.js`) | `updateGraph` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateNotInUse` (`examples/jsm/inspector/*.js`) | `updateNotInUse` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateSplitButtonsState` (`examples/jsm/inspector/*.js`) | `updateSplitButtonsState` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateText` (`examples/jsm/inspector/*.js`) | `updateText` | `ThreeHelpers` | done | Native inspector UI core type |
| `updateVisibleBlocks` (`examples/jsm/inspector/*.js`) | `updateVisibleBlocks` | `ThreeHelpers` | done | Native inspector UI core type |
| `url` (`examples/jsm/inspector/*.js`) | `url` | `ThreeHelpers` | done | Native inspector UI core type |
| `viewModeSelect` (`examples/jsm/inspector/*.js`) | `viewModeSelect` | `ThreeHelpers` | done | Native inspector UI core type |
| `viewer` (`examples/jsm/inspector/*.js`) | `viewer` | `ThreeHelpers` | done | Native inspector UI core type |

| `Compatibility` (`examples/jsm/**/*.js`) | `Compatibility` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `DRACOExporterError` (`examples/jsm/**/*.js`) | `DRACOExporterError` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `Kind` (`examples/jsm/**/*.js`) | `Kind` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletAttributeLayout` (`examples/jsm/**/*.js`) | `MeshletAttributeLayout` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletBatch` (`examples/jsm/**/*.js`) | `MeshletBatch` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletBatchInstance` (`examples/jsm/**/*.js`) | `MeshletBatchInstance` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletCluster` (`examples/jsm/**/*.js`) | `MeshletCluster` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletClusterSet` (`examples/jsm/**/*.js`) | `MeshletClusterSet` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletClusterizer` (`examples/jsm/**/*.js`) | `MeshletClusterizer` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletCulling` (`examples/jsm/**/*.js`) | `MeshletCulling` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletCullingCapacity` (`examples/jsm/**/*.js`) | `MeshletCullingCapacity` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletDrawMaterial` (`examples/jsm/**/*.js`) | `MeshletDrawMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletHZBComputeNode` (`examples/jsm/**/*.js`) | `MeshletHZBComputeNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletHZBLevel` (`examples/jsm/**/*.js`) | `MeshletHZBLevel` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletLevel` (`examples/jsm/**/*.js`) | `MeshletLevel` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletOcclusion` (`examples/jsm/**/*.js`) | `MeshletOcclusion` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletPipelineError` (`examples/jsm/**/*.js`) | `MeshletPipelineError` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletPipelineInfo` (`examples/jsm/**/*.js`) | `MeshletPipelineInfo` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletRenderResult` (`examples/jsm/**/*.js`) | `MeshletRenderResult` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `MeshletTriangle` (`examples/jsm/**/*.js`) | `MeshletTriangle` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `TSLGraphLoader` (`examples/jsm/**/*.js`) | `TSLGraphLoader` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `TSLGraphLoaderApplier` (`examples/jsm/**/*.js`) | `TSLGraphLoaderApplier` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `TSLGraphLoaderError` (`examples/jsm/**/*.js`) | `TSLGraphLoaderError` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `TSLGraphMaterialFunction` (`examples/jsm/**/*.js`) | `TSLGraphMaterialFunction` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `VisibilityBufferDrawingPipeline` (`examples/jsm/**/*.js`) | `VisibilityBufferDrawingPipeline` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `VisibilityBufferRenderResult` (`examples/jsm/**/*.js`) | `VisibilityBufferRenderResult` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `VisibilityBufferView` (`examples/jsm/**/*.js`) | `VisibilityBufferView` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeBufferAttribute` (`examples/jsm/**/*.js`) | `WebGLNodeBufferAttribute` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeBuilderContext` (`examples/jsm/**/*.js`) | `WebGLNodeBuilderContext` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeBuilderUniform` (`examples/jsm/**/*.js`) | `WebGLNodeBuilderUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeBuilderUniformGroup` (`examples/jsm/**/*.js`) | `WebGLNodeBuilderUniformGroup` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeBuilderUniforms` (`examples/jsm/**/*.js`) | `WebGLNodeBuilderUniforms` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeCachedProgram` (`examples/jsm/**/*.js`) | `WebGLNodeCachedProgram` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeEnvironmentNode` (`examples/jsm/**/*.js`) | `WebGLNodeEnvironmentNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeFogNode` (`examples/jsm/**/*.js`) | `WebGLNodeFogNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeLightInfo` (`examples/jsm/**/*.js`) | `WebGLNodeLightInfo` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeLightsNode` (`examples/jsm/**/*.js`) | `WebGLNodeLightsNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeMaterialOutputNode` (`examples/jsm/**/*.js`) | `WebGLNodeMaterialOutputNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeMaterialProperties` (`examples/jsm/**/*.js`) | `WebGLNodeMaterialProperties` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeOutputNode` (`examples/jsm/**/*.js`) | `WebGLNodeOutputNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodePMREMNode` (`examples/jsm/**/*.js`) | `WebGLNodePMREMNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeProgram` (`examples/jsm/**/*.js`) | `WebGLNodeProgram` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeRenderFrame` (`examples/jsm/**/*.js`) | `WebGLNodeRenderFrame` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeRendererAdapter` (`examples/jsm/**/*.js`) | `WebGLNodeRendererAdapter` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeSceneContext` (`examples/jsm/**/*.js`) | `WebGLNodeSceneContext` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeShaderParameters` (`examples/jsm/**/*.js`) | `WebGLNodeShaderParameters` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeShadowNode` (`examples/jsm/**/*.js`) | `WebGLNodeShadowNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodeValueNode` (`examples/jsm/**/*.js`) | `WebGLNodeValueNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodesHandler` (`examples/jsm/**/*.js`) | `WebGLNodesHandler` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `WebGLNodesRenderer` (`examples/jsm/**/*.js`) | `WebGLNodesRenderer` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `_latestBuilder` (`examples/jsm/**/*.js`) | `_latestBuilder` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `a` (`examples/jsm/**/*.js`) | `a` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `abort` (`examples/jsm/**/*.js`) | `abort` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `addNode` (`examples/jsm/**/*.js`) | `addNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `advanceRenderFrame` (`examples/jsm/**/*.js`) | `advanceRenderFrame` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `ambientColorUniform` (`examples/jsm/**/*.js`) | `ambientColorUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `ambientLights` (`examples/jsm/**/*.js`) | `ambientLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `attributeLayout` (`examples/jsm/**/*.js`) | `attributeLayout` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `attributeName` (`examples/jsm/**/*.js`) | `attributeName` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `attributeNodeType` (`examples/jsm/**/*.js`) | `attributeNodeType` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `b` (`examples/jsm/**/*.js`) | `b` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `backfaceRatio` (`examples/jsm/**/*.js`) | `backfaceRatio` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `batches` (`examples/jsm/**/*.js`) | `batches` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `beginRender` (`examples/jsm/**/*.js`) | `beginRender` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `bias` (`examples/jsm/**/*.js`) | `bias` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `boundingBox` (`examples/jsm/**/*.js`) | `boundingBox` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `boundingSphere` (`examples/jsm/**/*.js`) | `boundingSphere` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `bufferAttributes` (`examples/jsm/**/*.js`) | `bufferAttributes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `build` (`examples/jsm/**/*.js`) | `build` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `builder` (`examples/jsm/**/*.js`) | `builder` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `c` (`examples/jsm/**/*.js`) | `c` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `cacheAttributes` (`examples/jsm/**/*.js`) | `cacheAttributes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `cacheKey` (`examples/jsm/**/*.js`) | `cacheKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `capacity` (`examples/jsm/**/*.js`) | `capacity` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `chunks` (`examples/jsm/**/*.js`) | `chunks` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `clusterCount` (`examples/jsm/**/*.js`) | `clusterCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `clusters` (`examples/jsm/**/*.js`) | `clusters` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `coarseScreenRadius` (`examples/jsm/**/*.js`) | `coarseScreenRadius` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `collectUniformsGroups` (`examples/jsm/**/*.js`) | `collectUniformsGroups` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `colorAt` (`examples/jsm/**/*.js`) | `colorAt` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `colorUniform` (`examples/jsm/**/*.js`) | `colorUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `computeNodes` (`examples/jsm/**/*.js`) | `computeNodes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `cone` (`examples/jsm/**/*.js`) | `cone` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `coneAxis` (`examples/jsm/**/*.js`) | `coneAxis` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `coneCutoff` (`examples/jsm/**/*.js`) | `coneCutoff` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `connectRendererGeneratorIfNeeded` (`examples/jsm/**/*.js`) | `connectRendererGeneratorIfNeeded` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `context` (`examples/jsm/**/*.js`) | `context` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `createAlphaDepthMaterial` (`examples/jsm/**/*.js`) | `createAlphaDepthMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `createDebugMaterial` (`examples/jsm/**/*.js`) | `createDebugMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `createDrawMaterial` (`examples/jsm/**/*.js`) | `createDrawMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `createOcclusion` (`examples/jsm/**/*.js`) | `createOcclusion` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `createView` (`examples/jsm/**/*.js`) | `createView` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `currentProgram` (`examples/jsm/**/*.js`) | `currentProgram` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `customCacheKey` (`examples/jsm/**/*.js`) | `customCacheKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `debug` (`examples/jsm/**/*.js`) | `debug` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `debugHashColor` (`examples/jsm/**/*.js`) | `debugHashColor` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `decay` (`examples/jsm/**/*.js`) | `decay` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `decodeObjects` (`examples/jsm/**/*.js`) | `decodeObjects` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `decodeSpeed` (`examples/jsm/**/*.js`) | `decodeSpeed` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `deformed` (`examples/jsm/**/*.js`) | `deformed` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `densityUniform` (`examples/jsm/**/*.js`) | `densityUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `depth` (`examples/jsm/**/*.js`) | `depth` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `depthAt` (`examples/jsm/**/*.js`) | `depthAt` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `depthPrepass` (`examples/jsm/**/*.js`) | `depthPrepass` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `depthTexture` (`examples/jsm/**/*.js`) | `depthTexture` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `direction` (`examples/jsm/**/*.js`) | `direction` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `directionalLights` (`examples/jsm/**/*.js`) | `directionalLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `distance` (`examples/jsm/**/*.js`) | `distance` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `drawCallCount` (`examples/jsm/**/*.js`) | `drawCallCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `encodeSpeed` (`examples/jsm/**/*.js`) | `encodeSpeed` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `encoderMethod` (`examples/jsm/**/*.js`) | `encoderMethod` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `environmentNode` (`examples/jsm/**/*.js`) | `environmentNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `environmentTexture` (`examples/jsm/**/*.js`) | `environmentTexture` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `errorDescription` (`examples/jsm/**/*.js`) | `errorDescription` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `exportColor` (`examples/jsm/**/*.js`) | `exportColor` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `exportNormals` (`examples/jsm/**/*.js`) | `exportNormals` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `exportUvs` (`examples/jsm/**/*.js`) | `exportUvs` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `exposure` (`examples/jsm/**/*.js`) | `exposure` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `farUniform` (`examples/jsm/**/*.js`) | `farUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `finishRender` (`examples/jsm/**/*.js`) | `finishRender` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `fogNode` (`examples/jsm/**/*.js`) | `fogNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `fragment` (`examples/jsm/**/*.js`) | `fragment` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `fragmentFunction` (`examples/jsm/**/*.js`) | `fragmentFunction` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `frustumCulled` (`examples/jsm/**/*.js`) | `frustumCulled` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `generateUniformsList` (`examples/jsm/**/*.js`) | `generateUniformsList` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `geometry` (`examples/jsm/**/*.js`) | `geometry` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getCacheKey` (`examples/jsm/**/*.js`) | `getCacheKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getClusters` (`examples/jsm/**/*.js`) | `getClusters` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getEnvironmentNode` (`examples/jsm/**/*.js`) | `getEnvironmentNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getFogNode` (`examples/jsm/**/*.js`) | `getFogNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getObjectHash` (`examples/jsm/**/*.js`) | `getObjectHash` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getOutput` (`examples/jsm/**/*.js`) | `getOutput` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getOutputCallback` (`examples/jsm/**/*.js`) | `getOutputCallback` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `getUniformBufferName` (`examples/jsm/**/*.js`) | `getUniformBufferName` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `gpuTransform` (`examples/jsm/**/*.js`) | `gpuTransform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `groundColor` (`examples/jsm/**/*.js`) | `groundColor` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hardwareTriangleCount` (`examples/jsm/**/*.js`) | `hardwareTriangleCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hasCompatibility` (`examples/jsm/**/*.js`) | `hasCompatibility` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hash` (`examples/jsm/**/*.js`) | `hash` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hemisphereLights` (`examples/jsm/**/*.js`) | `hemisphereLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hzbLevelCount` (`examples/jsm/**/*.js`) | `hzbLevelCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hzbLevels` (`examples/jsm/**/*.js`) | `hzbLevels` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `hzbSize` (`examples/jsm/**/*.js`) | `hzbSize` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `instanceColor` (`examples/jsm/**/*.js`) | `instanceColor` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `instanceIndex` (`examples/jsm/**/*.js`) | `instanceIndex` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `instanced` (`examples/jsm/**/*.js`) | `instanced` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `intensityUniform` (`examples/jsm/**/*.js`) | `intensityUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `isCube` (`examples/jsm/**/*.js`) | `isCube` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `isMeshletDrawingPipeline` (`examples/jsm/**/*.js`) | `isMeshletDrawingPipeline` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `isShadowNode` (`examples/jsm/**/*.js`) | `isShadowNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `isSupportedMaterial` (`examples/jsm/**/*.js`) | `isSupportedMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `isVisibilityBufferDrawingPipeline` (`examples/jsm/**/*.js`) | `isVisibilityBufferDrawingPipeline` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `itemSize` (`examples/jsm/**/*.js`) | `itemSize` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `kind` (`examples/jsm/**/*.js`) | `kind` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `latestBuilder` (`examples/jsm/**/*.js`) | `latestBuilder` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `levelIndex` (`examples/jsm/**/*.js`) | `levelIndex` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `levels` (`examples/jsm/**/*.js`) | `levels` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `libraryPath` (`examples/jsm/**/*.js`) | `libraryPath` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `lightsNode` (`examples/jsm/**/*.js`) | `lightsNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `loadAsync` (`examples/jsm/**/*.js`) | `loadAsync` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `lodCount` (`examples/jsm/**/*.js`) | `lodCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `lodThreshold` (`examples/jsm/**/*.js`) | `lodThreshold` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `makeRendererManaged` (`examples/jsm/**/*.js`) | `makeRendererManaged` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `manager` (`examples/jsm/**/*.js`) | `manager` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `material` (`examples/jsm/**/*.js`) | `material` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `materialVersion` (`examples/jsm/**/*.js`) | `materialVersion` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `materials` (`examples/jsm/**/*.js`) | `materials` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `maxChunks` (`examples/jsm/**/*.js`) | `maxChunks` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `maxRasterSize` (`examples/jsm/**/*.js`) | `maxRasterSize` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `message` (`examples/jsm/**/*.js`) | `message` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `metalSource` (`examples/jsm/**/*.js`) | `metalSource` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `minScreenRadius` (`examples/jsm/**/*.js`) | `minScreenRadius` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `nearUniform` (`examples/jsm/**/*.js`) | `nearUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `nodeFrame` (`examples/jsm/**/*.js`) | `nodeFrame` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `nodeUniform` (`examples/jsm/**/*.js`) | `nodeUniform` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `normalBias` (`examples/jsm/**/*.js`) | `normalBias` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `objectID` (`examples/jsm/**/*.js`) | `objectID` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `objects` (`examples/jsm/**/*.js`) | `objects` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `occlusion` (`examples/jsm/**/*.js`) | `occlusion` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `occlusionCulling` (`examples/jsm/**/*.js`) | `occlusionCulling` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `onBeforeRenderCallback` (`examples/jsm/**/*.js`) | `onBeforeRenderCallback` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `onDisposeMaterialCallback` (`examples/jsm/**/*.js`) | `onDisposeMaterialCallback` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `onUpdateProgram` (`examples/jsm/**/*.js`) | `onUpdateProgram` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `originalFragmentNode` (`examples/jsm/**/*.js`) | `originalFragmentNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `outputColorSpace` (`examples/jsm/**/*.js`) | `outputColorSpace` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `outputColorSpaceKey` (`examples/jsm/**/*.js`) | `outputColorSpaceKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `outputNode` (`examples/jsm/**/*.js`) | `outputNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `packedInstance` (`examples/jsm/**/*.js`) | `packedInstance` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `packedTriangle` (`examples/jsm/**/*.js`) | `packedTriangle` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `parseMaterial` (`examples/jsm/**/*.js`) | `parseMaterial` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `parseMaterials` (`examples/jsm/**/*.js`) | `parseMaterials` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `penumbra` (`examples/jsm/**/*.js`) | `penumbra` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `pixels` (`examples/jsm/**/*.js`) | `pixels` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `pointLights` (`examples/jsm/**/*.js`) | `pointLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `positions` (`examples/jsm/**/*.js`) | `positions` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `prepareAsync` (`examples/jsm/**/*.js`) | `prepareAsync` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `prevEnvironment` (`examples/jsm/**/*.js`) | `prevEnvironment` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `prevFog` (`examples/jsm/**/*.js`) | `prevFog` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `previousMatrixWorld` (`examples/jsm/**/*.js`) | `previousMatrixWorld` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `program` (`examples/jsm/**/*.js`) | `program` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `programKey` (`examples/jsm/**/*.js`) | `programKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `programWrapper` (`examples/jsm/**/*.js`) | `programWrapper` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `quantization` (`examples/jsm/**/*.js`) | `quantization` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `queue` (`examples/jsm/**/*.js`) | `queue` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `queueBudget` (`examples/jsm/**/*.js`) | `queueBudget` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `refresh` (`examples/jsm/**/*.js`) | `refresh` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `refreshLightsFromScene` (`examples/jsm/**/*.js`) | `refreshLightsFromScene` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `registerBufferAttribute` (`examples/jsm/**/*.js`) | `registerBufferAttribute` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `renderEnd` (`examples/jsm/**/*.js`) | `renderEnd` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `renderStart` (`examples/jsm/**/*.js`) | `renderStart` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `renderVisibility` (`examples/jsm/**/*.js`) | `renderVisibility` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `renderer` (`examples/jsm/**/*.js`) | `renderer` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `rendererObject` (`examples/jsm/**/*.js`) | `rendererObject` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `requestHeader` (`examples/jsm/**/*.js`) | `requestHeader` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `requestedLevel` (`examples/jsm/**/*.js`) | `requestedLevel` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `resolve` (`examples/jsm/**/*.js`) | `resolve` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `resolveOutput` (`examples/jsm/**/*.js`) | `resolveOutput` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `result` (`examples/jsm/**/*.js`) | `result` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `sceneContext` (`examples/jsm/**/*.js`) | `sceneContext` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setCacheKey` (`examples/jsm/**/*.js`) | `setCacheKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setIntensity` (`examples/jsm/**/*.js`) | `setIntensity` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setLibraryPath` (`examples/jsm/**/*.js`) | `setLibraryPath` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setObject` (`examples/jsm/**/*.js`) | `setObject` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setPath` (`examples/jsm/**/*.js`) | `setPath` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setRequestHeader` (`examples/jsm/**/*.js`) | `setRequestHeader` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setSubdivisionLevel` (`examples/jsm/**/*.js`) | `setSubdivisionLevel` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setWorkerLimit` (`examples/jsm/**/*.js`) | `setWorkerLimit` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `setupRenderTarget` (`examples/jsm/**/*.js`) | `setupRenderTarget` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `shaderProgram` (`examples/jsm/**/*.js`) | `shaderProgram` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `shadow` (`examples/jsm/**/*.js`) | `shadow` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `shadowLodThreshold` (`examples/jsm/**/*.js`) | `shadowLodThreshold` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `shadowMap` (`examples/jsm/**/*.js`) | `shadowMap` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `shadowNode` (`examples/jsm/**/*.js`) | `shadowNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `snippet` (`examples/jsm/**/*.js`) | `snippet` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `softwareTriangleCount` (`examples/jsm/**/*.js`) | `softwareTriangleCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `source` (`examples/jsm/**/*.js`) | `source` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `spotLights` (`examples/jsm/**/*.js`) | `spotLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `stage` (`examples/jsm/**/*.js`) | `stage` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `subdivisionLevel` (`examples/jsm/**/*.js`) | `subdivisionLevel` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `supportsTextureCompare` (`examples/jsm/**/*.js`) | `supportsTextureCompare` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `syncFromSource` (`examples/jsm/**/*.js`) | `syncFromSource` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `targetRatio` (`examples/jsm/**/*.js`) | `targetRatio` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `textureBindings` (`examples/jsm/**/*.js`) | `textureBindings` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `textureNode` (`examples/jsm/**/*.js`) | `textureNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `toneMapping` (`examples/jsm/**/*.js`) | `toneMapping` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `toneMappingKey` (`examples/jsm/**/*.js`) | `toneMappingKey` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `triangleCount` (`examples/jsm/**/*.js`) | `triangleCount` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `triangleIndex` (`examples/jsm/**/*.js`) | `triangleIndex` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `triangleStart` (`examples/jsm/**/*.js`) | `triangleStart` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `triangles` (`examples/jsm/**/*.js`) | `triangles` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `tslGraphFns` (`examples/jsm/**/*.js`) | `tslGraphFns` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformBindings` (`examples/jsm/**/*.js`) | `uniformBindings` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformGroups` (`examples/jsm/**/*.js`) | `uniformGroups` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformNames` (`examples/jsm/**/*.js`) | `uniformNames` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformNode` (`examples/jsm/**/*.js`) | `uniformNode` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformsGroups` (`examples/jsm/**/*.js`) | `uniformsGroups` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uniformsList` (`examples/jsm/**/*.js`) | `uniformsList` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateBeforeNodes` (`examples/jsm/**/*.js`) | `updateBeforeNodes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateGeometryAttributes` (`examples/jsm/**/*.js`) | `updateGeometryAttributes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateLights` (`examples/jsm/**/*.js`) | `updateLights` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateNodes` (`examples/jsm/**/*.js`) | `updateNodes` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateRenderFrame` (`examples/jsm/**/*.js`) | `updateRenderFrame` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `updateShaderParameters` (`examples/jsm/**/*.js`) | `updateShaderParameters` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `uploadTextures` (`examples/jsm/**/*.js`) | `uploadTextures` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `valueNodeType` (`examples/jsm/**/*.js`) | `valueNodeType` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `vertex` (`examples/jsm/**/*.js`) | `vertex` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `vertexFunction` (`examples/jsm/**/*.js`) | `vertexFunction` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `vertexIndices` (`examples/jsm/**/*.js`) | `vertexIndices` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `visibility` (`examples/jsm/**/*.js`) | `visibility` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `warnings` (`examples/jsm/**/*.js`) | `warnings` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `workerLimit` (`examples/jsm/**/*.js`) | `workerLimit` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |
| `write` (`examples/jsm/**/*.js`) | `write` | `ThreeSwift` | done | Native Swift parity API for Three.js add-on type |

| `TSWImageDimensions` (`Scripts/check-objc-api.swift`) | `TSWImageDimensions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCanvas2D` (`Scripts/check-objc-api.swift`) | `TSWCanvas2D` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCGContextCanvas` (`Scripts/check-objc-api.swift`) | `TSWCGContextCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImageSource` (`Scripts/check-objc-api.swift`) | `TSWImageSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImageUtils` (`Scripts/check-objc-api.swift`) | `TSWImageUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureSource` (`Scripts/check-objc-api.swift`) | `TSWTextureSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSource` (`Scripts/check-objc-api.swift`) | `TSWSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureUtilsError` (`Scripts/check-objc-api.swift`) | `TSWTextureUtilsError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCompressedArrayTexture` (`Scripts/check-objc-api.swift`) | `TSWCompressedArrayTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCompressedCubeTexture` (`Scripts/check-objc-api.swift`) | `TSWCompressedCubeTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCubeDepthTexture` (`Scripts/check-objc-api.swift`) | `TSWCubeDepthTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDepthCompareFunction` (`Scripts/check-objc-api.swift`) | `TSWDepthCompareFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExternalTexture` (`Scripts/check-objc-api.swift`) | `TSWExternalTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFramebufferTexture` (`Scripts/check-objc-api.swift`) | `TSWFramebufferTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHTMLTexture` (`Scripts/check-objc-api.swift`) | `TSWHTMLTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVideoFrameSource` (`Scripts/check-objc-api.swift`) | `TSWVideoFrameSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVideoFrameTexture` (`Scripts/check-objc-api.swift`) | `TSWVideoFrameTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsPointerType` (`Scripts/check-objc-api.swift`) | `TSWControlsPointerType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsWheelDeltaMode` (`Scripts/check-objc-api.swift`) | `TSWControlsWheelDeltaMode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsMouseAction` (`Scripts/check-objc-api.swift`) | `TSWControlsMouseAction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsTouchAction` (`Scripts/check-objc-api.swift`) | `TSWControlsTouchAction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsRect` (`Scripts/check-objc-api.swift`) | `TSWControlsRect` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsPointerEvent` (`Scripts/check-objc-api.swift`) | `TSWControlsPointerEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsWheelEvent` (`Scripts/check-objc-api.swift`) | `TSWControlsWheelEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsKeyEvent` (`Scripts/check-objc-api.swift`) | `TSWControlsKeyEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWArcballMouseAction` (`Scripts/check-objc-api.swift`) | `TSWArcballMouseAction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRCompression` (`Scripts/check-objc-api.swift`) | `TSWEXRCompression` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRExportError` (`Scripts/check-objc-api.swift`) | `TSWEXRExportError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDZExportError` (`Scripts/check-objc-api.swift`) | `TSWUSDZExportError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDZTextureUtils` (`Scripts/check-objc-api.swift`) | `TSWUSDZTextureUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPLYExportResult` (`Scripts/check-objc-api.swift`) | `TSWPLYExportResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSTLExportResult` (`Scripts/check-objc-api.swift`) | `TSWSTLExportResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAudioSourceType` (`Scripts/check-objc-api.swift`) | `TSWAudioSourceType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAudioDistanceModel` (`Scripts/check-objc-api.swift`) | `TSWAudioDistanceModel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAudioContextError` (`Scripts/check-objc-api.swift`) | `TSWAudioContextError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnalyserNode` (`Scripts/check-objc-api.swift`) | `TSWAnalyserNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAudioContext` (`Scripts/check-objc-api.swift`) | `TSWAudioContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAbortSignal` (`Scripts/check-objc-api.swift`) | `TSWAbortSignal` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAbortController` (`Scripts/check-objc-api.swift`) | `TSWAbortController` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWConsoleFunction` (`Scripts/check-objc-api.swift`) | `TSWConsoleFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEventListener` (`Scripts/check-objc-api.swift`) | `TSWEventListener` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEventDispatcher` (`Scripts/check-objc-api.swift`) | `TSWEventDispatcher` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControlsMouseButtons` (`Scripts/check-objc-api.swift`) | `TSWControlsMouseButtons` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTouchButtons` (`Scripts/check-objc-api.swift`) | `TSWTouchButtons` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWControls` (`Scripts/check-objc-api.swift`) | `TSWControls` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLoaderProgress` (`Scripts/check-objc-api.swift`) | `TSWLoaderProgress` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLoader` (`Scripts/check-objc-api.swift`) | `TSWLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMOUSE` (`Scripts/check-objc-api.swift`) | `TSWMOUSE` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTOUCH` (`Scripts/check-objc-api.swift`) | `TSWTOUCH` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRaycastFace` (`Scripts/check-objc-api.swift`) | `TSWRaycastFace` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRaycasterCamera` (`Scripts/check-objc-api.swift`) | `TSWRaycasterCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRaycasterXRController` (`Scripts/check-objc-api.swift`) | `TSWRaycasterXRController` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderTarget3D` (`Scripts/check-objc-api.swift`) | `TSWRenderTarget3D` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGL3DRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWWebGL3DRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLArrayRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWWebGLArrayRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWWebGLRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureDataType` (`Scripts/check-objc-api.swift`) | `TSWTextureDataType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureFilter` (`Scripts/check-objc-api.swift`) | `TSWTextureFilter` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureFormat` (`Scripts/check-objc-api.swift`) | `TSWTextureFormat` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureMapping` (`Scripts/check-objc-api.swift`) | `TSWTextureMapping` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureWrapping` (`Scripts/check-objc-api.swift`) | `TSWTextureWrapping` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTimer` (`Scripts/check-objc-api.swift`) | `TSWTimer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTypedArrayKind` (`Scripts/check-objc-api.swift`) | `TSWTypedArrayKind` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTypedArrayBuffer` (`Scripts/check-objc-api.swift`) | `TSWTypedArrayBuffer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTypedArray` (`Scripts/check-objc-api.swift`) | `TSWTypedArray` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformValue` (`Scripts/check-objc-api.swift`) | `TSWUniformValue` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformsLib` (`Scripts/check-objc-api.swift`) | `TSWUniformsLib` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformsUtils` (`Scripts/check-objc-api.swift`) | `TSWUniformsUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUpdateRange` (`Scripts/check-objc-api.swift`) | `TSWUpdateRange` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUsage` (`Scripts/check-objc-api.swift`) | `TSWUsage` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBindMode` (`Scripts/check-objc-api.swift`) | `TSWBindMode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCameraView` (`Scripts/check-objc-api.swift`) | `TSWCameraView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCamera` (`Scripts/check-objc-api.swift`) | `TSWCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWArrayCamera` (`Scripts/check-objc-api.swift`) | `TSWArrayCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWClippingGroup` (`Scripts/check-objc-api.swift`) | `TSWClippingGroup` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorEnvironment` (`Scripts/check-objc-api.swift`) | `TSWColorEnvironment` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCubeCamera` (`Scripts/check-objc-api.swift`) | `TSWCubeCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLightShadow` (`Scripts/check-objc-api.swift`) | `TSWLightShadow` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDirectionalLightShadow` (`Scripts/check-objc-api.swift`) | `TSWDirectionalLightShadow` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPointLightShadow` (`Scripts/check-objc-api.swift`) | `TSWPointLightShadow` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSpotLightShadow` (`Scripts/check-objc-api.swift`) | `TSWSpotLightShadow` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSunLightShadow` (`Scripts/check-objc-api.swift`) | `TSWSunLightShadow` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGaussianSplat` (`Scripts/check-objc-api.swift`) | `TSWGaussianSplat` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLight` (`Scripts/check-objc-api.swift`) | `TSWLight` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLightProbe` (`Scripts/check-objc-api.swift`) | `TSWLightProbe` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSunLight` (`Scripts/check-objc-api.swift`) | `TSWSunLight` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshSurfaceSampler` (`Scripts/check-objc-api.swift`) | `TSWMeshSurfaceSampler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSceneBackground` (`Scripts/check-objc-api.swift`) | `TSWSceneBackground` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSceneFog` (`Scripts/check-objc-api.swift`) | `TSWSceneFog` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShadowMesh` (`Scripts/check-objc-api.swift`) | `TSWShadowMesh` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStereoCamera` (`Scripts/check-objc-api.swift`) | `TSWStereoCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBatchedMeshError` (`Scripts/check-objc-api.swift`) | `TSWBatchedMeshError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBatchedMeshSortItem` (`Scripts/check-objc-api.swift`) | `TSWBatchedMeshSortItem` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBatchedMeshGeometryRange` (`Scripts/check-objc-api.swift`) | `TSWBatchedMeshGeometryRange` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBatchedMesh` (`Scripts/check-objc-api.swift`) | `TSWBatchedMesh` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebXRPose` (`Scripts/check-objc-api.swift`) | `TSWWebXRPose` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebXRInputState` (`Scripts/check-objc-api.swift`) | `TSWWebXRInputState` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebXRInputSource` (`Scripts/check-objc-api.swift`) | `TSWWebXRInputSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebXRControllerSpace` (`Scripts/check-objc-api.swift`) | `TSWWebXRControllerSpace` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebXRController` (`Scripts/check-objc-api.swift`) | `TSWWebXRController` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGeometryAttribute` (`Scripts/check-objc-api.swift`) | `TSWGeometryAttribute` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParametricFunctions` (`Scripts/check-objc-api.swift`) | `TSWParametricFunctions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParametricGeometry` (`Scripts/check-objc-api.swift`) | `TSWParametricGeometry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRoundedBoxGeometry` (`Scripts/check-objc-api.swift`) | `TSWRoundedBoxGeometry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWorldUVGenerator` (`Scripts/check-objc-api.swift`) | `TSWWorldUVGenerator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExtrudeGeometryOptions` (`Scripts/check-objc-api.swift`) | `TSWExtrudeGeometryOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExtrudeGeometry` (`Scripts/check-objc-api.swift`) | `TSWExtrudeGeometry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFrenetFrames` (`Scripts/check-objc-api.swift`) | `TSWFrenetFrames` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurve` (`Scripts/check-objc-api.swift`) | `TSWCurve` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurvePath` (`Scripts/check-objc-api.swift`) | `TSWCurvePath` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurves` (`Scripts/check-objc-api.swift`) | `TSWCurves` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInterpolations` (`Scripts/check-objc-api.swift`) | `TSWInterpolations` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNURBSUtils` (`Scripts/check-objc-api.swift`) | `TSWNURBSUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGrannyKnot` (`Scripts/check-objc-api.swift`) | `TSWGrannyKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHeartCurve` (`Scripts/check-objc-api.swift`) | `TSWHeartCurve` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVivianiCurve` (`Scripts/check-objc-api.swift`) | `TSWVivianiCurve` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKnotCurve` (`Scripts/check-objc-api.swift`) | `TSWKnotCurve` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHelixCurve` (`Scripts/check-objc-api.swift`) | `TSWHelixCurve` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTrefoilKnot` (`Scripts/check-objc-api.swift`) | `TSWTrefoilKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTorusKnot` (`Scripts/check-objc-api.swift`) | `TSWTorusKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCinquefoilKnot` (`Scripts/check-objc-api.swift`) | `TSWCinquefoilKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTrefoilPolynomialKnot` (`Scripts/check-objc-api.swift`) | `TSWTrefoilPolynomialKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFigureEightPolynomialKnot` (`Scripts/check-objc-api.swift`) | `TSWFigureEightPolynomialKnot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDecoratedTorusKnot4a` (`Scripts/check-objc-api.swift`) | `TSWDecoratedTorusKnot4a` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDecoratedTorusKnot4b` (`Scripts/check-objc-api.swift`) | `TSWDecoratedTorusKnot4b` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDecoratedTorusKnot5a` (`Scripts/check-objc-api.swift`) | `TSWDecoratedTorusKnot5a` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDecoratedTorusKnot5c` (`Scripts/check-objc-api.swift`) | `TSWDecoratedTorusKnot5c` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorMapStop` (`Scripts/check-objc-api.swift`) | `TSWColorMapStop` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorMapKeywords` (`Scripts/check-objc-api.swift`) | `TSWColorMapKeywords` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorTransfer` (`Scripts/check-objc-api.swift`) | `TSWColorTransfer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorSpace` (`Scripts/check-objc-api.swift`) | `TSWColorSpace` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorSpaceDefinition` (`Scripts/check-objc-api.swift`) | `TSWColorSpaceDefinition` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorManagement` (`Scripts/check-objc-api.swift`) | `TSWColorManagement` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCoordinateSystem` (`Scripts/check-objc-api.swift`) | `TSWCoordinateSystem` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEulerOrder` (`Scripts/check-objc-api.swift`) | `TSWEulerOrder` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInterpolantEnding` (`Scripts/check-objc-api.swift`) | `TSWInterpolantEnding` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInterpolant` (`Scripts/check-objc-api.swift`) | `TSWInterpolant` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCameraMatrixSource` (`Scripts/check-objc-api.swift`) | `TSWCameraMatrixSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWArrayCameraSource` (`Scripts/check-objc-api.swift`) | `TSWArrayCameraSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBufferAttributeReadable` (`Scripts/check-objc-api.swift`) | `TSWBufferAttributeReadable` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWObject3DBoundsSource` (`Scripts/check-objc-api.swift`) | `TSWObject3DBoundsSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSpriteFrustumSource` (`Scripts/check-objc-api.swift`) | `TSWSpriteFrustumSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFrustumArray` (`Scripts/check-objc-api.swift`) | `TSWFrustumArray` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBlendEquation` (`Scripts/check-objc-api.swift`) | `TSWBlendEquation` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBlendFactor` (`Scripts/check-objc-api.swift`) | `TSWBlendFactor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBlending` (`Scripts/check-objc-api.swift`) | `TSWBlending` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCombineOperation` (`Scripts/check-objc-api.swift`) | `TSWCombineOperation` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCullFace` (`Scripts/check-objc-api.swift`) | `TSWCullFace` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDepthFunc` (`Scripts/check-objc-api.swift`) | `TSWDepthFunc` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDepthPacking` (`Scripts/check-objc-api.swift`) | `TSWDepthPacking` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLSLVersion` (`Scripts/check-objc-api.swift`) | `TSWGLSLVersion` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNormalMapType` (`Scripts/check-objc-api.swift`) | `TSWNormalMapType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPrecision` (`Scripts/check-objc-api.swift`) | `TSWPrecision` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSide` (`Scripts/check-objc-api.swift`) | `TSWSide` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStencilFunc` (`Scripts/check-objc-api.swift`) | `TSWStencilFunc` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStencilOp` (`Scripts/check-objc-api.swift`) | `TSWStencilOp` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderSource` (`Scripts/check-objc-api.swift`) | `TSWShaderSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialColorConvertible` (`Scripts/check-objc-api.swift`) | `TSWMaterialColorConvertible` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterials` (`Scripts/check-objc-api.swift`) | `TSWMaterials` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLoopMode` (`Scripts/check-objc-api.swift`) | `TSWLoopMode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInterpolationMode` (`Scripts/check-objc-api.swift`) | `TSWInterpolationMode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationBlendMode` (`Scripts/check-objc-api.swift`) | `TSWAnimationBlendMode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationError` (`Scripts/check-objc-api.swift`) | `TSWAnimationError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationRoot` (`Scripts/check-objc-api.swift`) | `TSWAnimationRoot` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyBindingParsedPath` (`Scripts/check-objc-api.swift`) | `TSWPropertyBindingParsedPath` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyBindingTarget` (`Scripts/check-objc-api.swift`) | `TSWPropertyBindingTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyBindingList` (`Scripts/check-objc-api.swift`) | `TSWPropertyBindingList` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyBinding` (`Scripts/check-objc-api.swift`) | `TSWPropertyBinding` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyMixer` (`Scripts/check-objc-api.swift`) | `TSWPropertyMixer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKeyframeTrackSettings` (`Scripts/check-objc-api.swift`) | `TSWKeyframeTrackSettings` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBezierInterpolant` (`Scripts/check-objc-api.swift`) | `TSWBezierInterpolant` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationObjectGroup` (`Scripts/check-objc-api.swift`) | `TSWAnimationObjectGroup` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMorphAnimMesh` (`Scripts/check-objc-api.swift`) | `TSWMorphAnimMesh` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBlurShaderUtils` (`Scripts/check-objc-api.swift`) | `TSWBlurShaderUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDepthLimitedBlurShader` (`Scripts/check-objc-api.swift`) | `TSWDepthLimitedBlurShader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBokehShader2` (`Scripts/check-objc-api.swift`) | `TSWBokehShader2` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFullScreenQuad` (`Scripts/check-objc-api.swift`) | `TSWFullScreenQuad` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCubeTexturePass` (`Scripts/check-objc-api.swift`) | `TSWCubeTexturePass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGlitchPass` (`Scripts/check-objc-api.swift`) | `TSWGlitchPass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUTPass` (`Scripts/check-objc-api.swift`) | `TSWLUTPass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderPixelatedPass` (`Scripts/check-objc-api.swift`) | `TSWRenderPixelatedPass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderTransitionPass` (`Scripts/check-objc-api.swift`) | `TSWRenderTransitionPass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSMAAPass` (`Scripts/check-objc-api.swift`) | `TSWSMAAPass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSMAAShader` (`Scripts/check-objc-api.swift`) | `TSWSMAAShader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSavePass` (`Scripts/check-objc-api.swift`) | `TSWSavePass` | `ThreeObjC` | done | Objective-C facade for public Swift API type |

| `TSWLUTParameters` (`Scripts/check-objc-api.swift`) | `TSWLUTParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorGradingParameters` (`Scripts/check-objc-api.swift`) | `TSWColorGradingParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorTabController` (`Scripts/check-objc-api.swift`) | `TSWInspectorTabController` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWProfilerInspectorHost` (`Scripts/check-objc-api.swift`) | `TSWProfilerInspectorHost` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTSLGraphMaterialFunction` (`Scripts/check-objc-api.swift`) | `TSWTSLGraphMaterialFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorBase` (`Scripts/check-objc-api.swift`) | `TSWInspectorBase` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorCanvasTarget` (`Scripts/check-objc-api.swift`) | `TSWInspectorCanvasTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorClassList` (`Scripts/check-objc-api.swift`) | `TSWInspectorClassList` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorColorValue` (`Scripts/check-objc-api.swift`) | `TSWInspectorColorValue` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorCycle` (`Scripts/check-objc-api.swift`) | `TSWInspectorCycle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorDisplayCycle` (`Scripts/check-objc-api.swift`) | `TSWInspectorDisplayCycle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorElement` (`Scripts/check-objc-api.swift`) | `TSWInspectorElement` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorEvent` (`Scripts/check-objc-api.swift`) | `TSWInspectorEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorExtension` (`Scripts/check-objc-api.swift`) | `TSWInspectorExtension` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorExtensionDescriptor` (`Scripts/check-objc-api.swift`) | `TSWInspectorExtensionDescriptor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorFrame` (`Scripts/check-objc-api.swift`) | `TSWInspectorFrame` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorInfoIcon` (`Scripts/check-objc-api.swift`) | `TSWInspectorInfoIcon` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorMemoryInfo` (`Scripts/check-objc-api.swift`) | `TSWInspectorMemoryInfo` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorNodeFrame` (`Scripts/check-objc-api.swift`) | `TSWInspectorNodeFrame` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorOptions` (`Scripts/check-objc-api.swift`) | `TSWInspectorOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorRendererSource` (`Scripts/check-objc-api.swift`) | `TSWInspectorRendererSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorStackTrace` (`Scripts/check-objc-api.swift`) | `TSWInspectorStackTrace` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorStatsContainer` (`Scripts/check-objc-api.swift`) | `TSWInspectorStatsContainer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorStatsData` (`Scripts/check-objc-api.swift`) | `TSWInspectorStatsData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorStyleDeclaration` (`Scripts/check-objc-api.swift`) | `TSWInspectorStyleDeclaration` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorTabBase` (`Scripts/check-objc-api.swift`) | `TSWInspectorTabBase` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorTimestampQuery` (`Scripts/check-objc-api.swift`) | `TSWInspectorTimestampQuery` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorValueSpan` (`Scripts/check-objc-api.swift`) | `TSWInspectorValueSpan` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspectorWindowEvents` (`Scripts/check-objc-api.swift`) | `TSWInspectorWindowEvents` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInstancedMeshGenerator` (`Scripts/check-objc-api.swift`) | `TSWInstancedMeshGenerator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWItem` (`Scripts/check-objc-api.swift`) | `TSWItem` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUT3DStyle` (`Scripts/check-objc-api.swift`) | `TSWLUT3DStyle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLightProbeGeneratorError` (`Scripts/check-objc-api.swift`) | `TSWLightProbeGeneratorError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLightProbeGridWebGLError` (`Scripts/check-objc-api.swift`) | `TSWLightProbeGridWebGLError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWList` (`Scripts/check-objc-api.swift`) | `TSWList` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMemory` (`Scripts/check-objc-api.swift`) | `TSWMemory` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletAttributeLayout` (`Scripts/check-objc-api.swift`) | `TSWMeshletAttributeLayout` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletBatch` (`Scripts/check-objc-api.swift`) | `TSWMeshletBatch` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletBatchInstance` (`Scripts/check-objc-api.swift`) | `TSWMeshletBatchInstance` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletCluster` (`Scripts/check-objc-api.swift`) | `TSWMeshletCluster` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletClusterSet` (`Scripts/check-objc-api.swift`) | `TSWMeshletClusterSet` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletClusterizer` (`Scripts/check-objc-api.swift`) | `TSWMeshletClusterizer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletCulling` (`Scripts/check-objc-api.swift`) | `TSWMeshletCulling` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStyle` (`Scripts/check-objc-api.swift`) | `TSWStyle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTSLGraphLoader` (`Scripts/check-objc-api.swift`) | `TSWTSLGraphLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTSLGraphLoaderApplier` (`Scripts/check-objc-api.swift`) | `TSWTSLGraphLoaderApplier` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTSLGraphLoaderError` (`Scripts/check-objc-api.swift`) | `TSWTSLGraphLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTab` (`Scripts/check-objc-api.swift`) | `TSWTab` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTabOptions` (`Scripts/check-objc-api.swift`) | `TSWTabOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureHelperGPU` (`Scripts/check-objc-api.swift`) | `TSWTextureHelperGPU` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowBounds` (`Scripts/check-objc-api.swift`) | `TSWTileShadowBounds` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowCoordNodes` (`Scripts/check-objc-api.swift`) | `TSWTileShadowCoordNodes` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowEntry` (`Scripts/check-objc-api.swift`) | `TSWTileShadowEntry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowNode` (`Scripts/check-objc-api.swift`) | `TSWTileShadowNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowNodeConfig` (`Scripts/check-objc-api.swift`) | `TSWTileShadowNodeConfig` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowNodeHelper` (`Scripts/check-objc-api.swift`) | `TSWTileShadowNodeHelper` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowNodeHelperError` (`Scripts/check-objc-api.swift`) | `TSWTileShadowNodeHelperError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowNodeOptions` (`Scripts/check-objc-api.swift`) | `TSWTileShadowNodeOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowRenderItem` (`Scripts/check-objc-api.swift`) | `TSWTileShadowRenderItem` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTileShadowTile` (`Scripts/check-objc-api.swift`) | `TSWTileShadowTile` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTimeline` (`Scripts/check-objc-api.swift`) | `TSWTimeline` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTimelineCall` (`Scripts/check-objc-api.swift`) | `TSWTimelineCall` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTimelineFrame` (`Scripts/check-objc-api.swift`) | `TSWTimelineFrame` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTreeMaterialParameters` (`Scripts/check-objc-api.swift`) | `TSWTreeMaterialParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUnwrapUVsChart` (`Scripts/check-objc-api.swift`) | `TSWUnwrapUVsChart` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUnwrapUVsMesh` (`Scripts/check-objc-api.swift`) | `TSWUnwrapUVsMesh` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUnwrapUVsWarnings` (`Scripts/check-objc-api.swift`) | `TSWUnwrapUVsWarnings` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIConeSample` (`Scripts/check-objc-api.swift`) | `TSWVXGIConeSample` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIConeTracer` (`Scripts/check-objc-api.swift`) | `TSWVXGIConeTracer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIConeTracerOptions` (`Scripts/check-objc-api.swift`) | `TSWVXGIConeTracerOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIGatherResult` (`Scripts/check-objc-api.swift`) | `TSWVXGIGatherResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIIrradianceOptions` (`Scripts/check-objc-api.swift`) | `TSWVXGIIrradianceOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIIrradianceSampler` (`Scripts/check-objc-api.swift`) | `TSWVXGIIrradianceSampler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGINode` (`Scripts/check-objc-api.swift`) | `TSWVXGINode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIPassTextureNode` (`Scripts/check-objc-api.swift`) | `TSWVXGIPassTextureNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGISample` (`Scripts/check-objc-api.swift`) | `TSWVXGISample` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGISceneCollectionOptions` (`Scripts/check-objc-api.swift`) | `TSWVXGISceneCollectionOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGISolidVoxelOptions` (`Scripts/check-objc-api.swift`) | `TSWVXGISolidVoxelOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGITexture3D` (`Scripts/check-objc-api.swift`) | `TSWVXGITexture3D` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGITriangleCollection` (`Scripts/check-objc-api.swift`) | `TSWVXGITriangleCollection` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVXGIVolume` (`Scripts/check-objc-api.swift`) | `TSWVXGIVolume` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValue` (`Scripts/check-objc-api.swift`) | `TSWValue` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletCullingCapacity` (`Scripts/check-objc-api.swift`) | `TSWMeshletCullingCapacity` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletDrawMaterial` (`Scripts/check-objc-api.swift`) | `TSWMeshletDrawMaterial` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletDrawingPipeline` (`Scripts/check-objc-api.swift`) | `TSWMeshletDrawingPipeline` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletGeometryError` (`Scripts/check-objc-api.swift`) | `TSWMeshletGeometryError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletHZBComputeNode` (`Scripts/check-objc-api.swift`) | `TSWMeshletHZBComputeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletHZBLevel` (`Scripts/check-objc-api.swift`) | `TSWMeshletHZBLevel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletLevel` (`Scripts/check-objc-api.swift`) | `TSWMeshletLevel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletOcclusion` (`Scripts/check-objc-api.swift`) | `TSWMeshletOcclusion` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletPipelineError` (`Scripts/check-objc-api.swift`) | `TSWMeshletPipelineError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletPipelineInfo` (`Scripts/check-objc-api.swift`) | `TSWMeshletPipelineInfo` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletRenderResult` (`Scripts/check-objc-api.swift`) | `TSWMeshletRenderResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshletTriangle` (`Scripts/check-objc-api.swift`) | `TSWMeshletTriangle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWModule` (`Scripts/check-objc-api.swift`) | `TSWModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNRRDLoaderError` (`Scripts/check-objc-api.swift`) | `TSWNRRDLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWObjectStats` (`Scripts/check-objc-api.swift`) | `TSWObjectStats` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOutputModule` (`Scripts/check-objc-api.swift`) | `TSWOutputModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOutputParams` (`Scripts/check-objc-api.swift`) | `TSWOutputParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParameterEditor` (`Scripts/check-objc-api.swift`) | `TSWParameterEditor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParameterRecord` (`Scripts/check-objc-api.swift`) | `TSWParameterRecord` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParameters` (`Scripts/check-objc-api.swift`) | `TSWParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParametersGroup` (`Scripts/check-objc-api.swift`) | `TSWParametersGroup` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParametersOptions` (`Scripts/check-objc-api.swift`) | `TSWParametersOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParsedCube` (`Scripts/check-objc-api.swift`) | `TSWParsedCube` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPerformance` (`Scripts/check-objc-api.swift`) | `TSWPerformance` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWProfiler` (`Scripts/check-objc-api.swift`) | `TSWProfiler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWProfilerEvent` (`Scripts/check-objc-api.swift`) | `TSWProfilerEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWProfilerOptions` (`Scripts/check-objc-api.swift`) | `TSWProfilerOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRGBColor` (`Scripts/check-objc-api.swift`) | `TSWRGBColor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderStats` (`Scripts/check-objc-api.swift`) | `TSWRenderStats` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRendererInspector` (`Scripts/check-objc-api.swift`) | `TSWRendererInspector` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRendererModule` (`Scripts/check-objc-api.swift`) | `TSWRendererModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRendererParams` (`Scripts/check-objc-api.swift`) | `TSWRendererParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSatVibranceModule` (`Scripts/check-objc-api.swift`) | `TSWSatVibranceModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSatVibranceParams` (`Scripts/check-objc-api.swift`) | `TSWSatVibranceParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSaturationModule` (`Scripts/check-objc-api.swift`) | `TSWSaturationModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSaturationParams` (`Scripts/check-objc-api.swift`) | `TSWSaturationParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSceneOptimizerError` (`Scripts/check-objc-api.swift`) | `TSWSceneOptimizerError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSettings` (`Scripts/check-objc-api.swift`) | `TSWSettings` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSimplifyModifierError` (`Scripts/check-objc-api.swift`) | `TSWSimplifyModifierError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationPathHelper` (`Scripts/check-objc-api.swift`) | `TSWAnimationPathHelper` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBrightnessModule` (`Scripts/check-objc-api.swift`) | `TSWBrightnessModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBrightnessParams` (`Scripts/check-objc-api.swift`) | `TSWBrightnessParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWChannelMixer` (`Scripts/check-objc-api.swift`) | `TSWChannelMixer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWClusteredLightsNode` (`Scripts/check-objc-api.swift`) | `TSWClusteredLightsNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorGrading` (`Scripts/check-objc-api.swift`) | `TSWColorGrading` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorGradingOptions` (`Scripts/check-objc-api.swift`) | `TSWColorGradingOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorGradingParams` (`Scripts/check-objc-api.swift`) | `TSWColorGradingParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorWheel` (`Scripts/check-objc-api.swift`) | `TSWColorWheel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorWheelModule` (`Scripts/check-objc-api.swift`) | `TSWColorWheelModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorWheelValues` (`Scripts/check-objc-api.swift`) | `TSWColorWheelValues` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWComputeStats` (`Scripts/check-objc-api.swift`) | `TSWComputeStats` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWConsole` (`Scripts/check-objc-api.swift`) | `TSWConsole` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWContrastModule` (`Scripts/check-objc-api.swift`) | `TSWContrastModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWContrastParams` (`Scripts/check-objc-api.swift`) | `TSWContrastParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurveEditor` (`Scripts/check-objc-api.swift`) | `TSWCurveEditor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurveEditorOptions` (`Scripts/check-objc-api.swift`) | `TSWCurveEditorOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurvePoint` (`Scripts/check-objc-api.swift`) | `TSWCurvePoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurveSet` (`Scripts/check-objc-api.swift`) | `TSWCurveSet` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurvesModule` (`Scripts/check-objc-api.swift`) | `TSWCurvesModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCurvesParams` (`Scripts/check-objc-api.swift`) | `TSWCurvesParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDebugEnvironment` (`Scripts/check-objc-api.swift`) | `TSWDebugEnvironment` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDetachedTabLayout` (`Scripts/check-objc-api.swift`) | `TSWDetachedTabLayout` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDynamicLightsNode` (`Scripts/check-objc-api.swift`) | `TSWDynamicLightsNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExposureHueModule` (`Scripts/check-objc-api.swift`) | `TSWExposureHueModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExposureHueParams` (`Scripts/check-objc-api.swift`) | `TSWExposureHueParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExposureModule` (`Scripts/check-objc-api.swift`) | `TSWExposureModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExposureParams` (`Scripts/check-objc-api.swift`) | `TSWExposureParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExtension` (`Scripts/check-objc-api.swift`) | `TSWExtension` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGraph` (`Scripts/check-objc-api.swift`) | `TSWGraph` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGraphPoint` (`Scripts/check-objc-api.swift`) | `TSWGraphPoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGroundedSkyboxError` (`Scripts/check-objc-api.swift`) | `TSWGroundedSkyboxError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHSVColor` (`Scripts/check-objc-api.swift`) | `TSWHSVColor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHueModule` (`Scripts/check-objc-api.swift`) | `TSWHueModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHueParams` (`Scripts/check-objc-api.swift`) | `TSWHueParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImportedCubeInfo` (`Scripts/check-objc-api.swift`) | `TSWImportedCubeInfo` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImportedCubeModule` (`Scripts/check-objc-api.swift`) | `TSWImportedCubeModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImportedCubeParams` (`Scripts/check-objc-api.swift`) | `TSWImportedCubeParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInspector` (`Scripts/check-objc-api.swift`) | `TSWInspector` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueButton` (`Scripts/check-objc-api.swift`) | `TSWValueButton` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueButtonOptions` (`Scripts/check-objc-api.swift`) | `TSWValueButtonOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueCheckbox` (`Scripts/check-objc-api.swift`) | `TSWValueCheckbox` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueCheckboxOptions` (`Scripts/check-objc-api.swift`) | `TSWValueCheckboxOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueColor` (`Scripts/check-objc-api.swift`) | `TSWValueColor` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueColorOptions` (`Scripts/check-objc-api.swift`) | `TSWValueColorOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueNumber` (`Scripts/check-objc-api.swift`) | `TSWValueNumber` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueNumberOptions` (`Scripts/check-objc-api.swift`) | `TSWValueNumberOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueSelect` (`Scripts/check-objc-api.swift`) | `TSWValueSelect` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueSelectConfiguration` (`Scripts/check-objc-api.swift`) | `TSWValueSelectConfiguration` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueSelectOptions` (`Scripts/check-objc-api.swift`) | `TSWValueSelectOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueSlider` (`Scripts/check-objc-api.swift`) | `TSWValueSlider` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueSliderOptions` (`Scripts/check-objc-api.swift`) | `TSWValueSliderOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueString` (`Scripts/check-objc-api.swift`) | `TSWValueString` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWValueStringOptions` (`Scripts/check-objc-api.swift`) | `TSWValueStringOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVibranceModule` (`Scripts/check-objc-api.swift`) | `TSWVibranceModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVibranceParams` (`Scripts/check-objc-api.swift`) | `TSWVibranceParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWViewer` (`Scripts/check-objc-api.swift`) | `TSWViewer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWViewerCanvasData` (`Scripts/check-objc-api.swift`) | `TSWViewerCanvasData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVisibilityBufferDrawingPipeline` (`Scripts/check-objc-api.swift`) | `TSWVisibilityBufferDrawingPipeline` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVisibilityBufferRenderResult` (`Scripts/check-objc-api.swift`) | `TSWVisibilityBufferRenderResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVisibilityBufferView` (`Scripts/check-objc-api.swift`) | `TSWVisibilityBufferView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVolumeError` (`Scripts/check-objc-api.swift`) | `TSWVolumeError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWhiteBalanceModule` (`Scripts/check-objc-api.swift`) | `TSWWhiteBalanceModule` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWhiteBalanceParams` (`Scripts/check-objc-api.swift`) | `TSWWhiteBalanceParams` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCanvas` (`Scripts/check-objc-api.swift`) | `TSWMetalCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPoint` (`Scripts/check-objc-api.swift`) | `TSWMetalPoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalModifiers` (`Scripts/check-objc-api.swift`) | `TSWMetalModifiers` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPointerButton` (`Scripts/check-objc-api.swift`) | `TSWMetalPointerButton` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalGestureKind` (`Scripts/check-objc-api.swift`) | `TSWMetalGestureKind` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPointerEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalPointerEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalKeyEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalKeyEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalScrollEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalScrollEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalGestureEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalGestureEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalViewEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalViewEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCaptureError` (`Scripts/check-objc-api.swift`) | `TSWMetalCaptureError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalBinaryArchiveError` (`Scripts/check-objc-api.swift`) | `TSWMetalBinaryArchiveError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingError` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRenderError` (`Scripts/check-objc-api.swift`) | `TSWMetalRenderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDisplayTraits` (`Scripts/check-objc-api.swift`) | `TSWMetalDisplayTraits` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameMetrics` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameMetrics` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameMetricsRecorder` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameMetricsRecorder` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDeviceCapabilitiesThreadgroupSize` (`Scripts/check-objc-api.swift`) | `TSWMetalDeviceCapabilitiesThreadgroupSize` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDeviceCapabilities` (`Scripts/check-objc-api.swift`) | `TSWMetalDeviceCapabilities` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalReadback` (`Scripts/check-objc-api.swift`) | `TSWMetalReadback` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCubeRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWMetalCubeRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameCapture` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameCapture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalHeapAllocator` (`Scripts/check-objc-api.swift`) | `TSWMetalHeapAllocator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPipelineArchive` (`Scripts/check-objc-api.swift`) | `TSWMetalPipelineArchive` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingRay` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingRay` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingHit` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingHit` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingInstance` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingInstance` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingScene` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingScene` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWMetalRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalAppLifecycle` (`Scripts/check-objc-api.swift`) | `TSWMetalAppLifecycle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCAMetalLayerCanvas` (`Scripts/check-objc-api.swift`) | `TSWCAMetalLayerCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMTKViewCanvas` (`Scripts/check-objc-api.swift`) | `TSWMTKViewCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOffscreenMetalCanvas` (`Scripts/check-objc-api.swift`) | `TSWOffscreenMetalCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPlatformMetalView` (`Scripts/check-objc-api.swift`) | `TSWPlatformMetalView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPMREMGeneratorFromSceneOptions` (`Scripts/check-objc-api.swift`) | `TSWPMREMGeneratorFromSceneOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPMREMGenerator` (`Scripts/check-objc-api.swift`) | `TSWPMREMGenerator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderChunk` (`Scripts/check-objc-api.swift`) | `TSWShaderChunk` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderLibEntry` (`Scripts/check-objc-api.swift`) | `TSWShaderLibEntry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderLib` (`Scripts/check-objc-api.swift`) | `TSWShaderLib` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShadowMapType` (`Scripts/check-objc-api.swift`) | `TSWShadowMapType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShadowMapConfig` (`Scripts/check-objc-api.swift`) | `TSWShadowMapConfig` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWToneMapping` (`Scripts/check-objc-api.swift`) | `TSWToneMapping` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWClippingContext` (`Scripts/check-objc-api.swift`) | `TSWClippingContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderTargetOptions` (`Scripts/check-objc-api.swift`) | `TSWRenderTargetOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLCubeRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWWebGLCubeRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLUtils` (`Scripts/check-objc-api.swift`) | `TSWWebGLUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalView` (`Scripts/check-objc-api.swift`) | `TSWMetalView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodesRenderer` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodesRenderer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeRendererAdapter` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeRendererAdapter` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeBuilderContext` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeBuilderContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeBuilderUniform` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeBuilderUniform` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeBuilderUniforms` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeBuilderUniforms` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeBuilderUniformGroup` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeBuilderUniformGroup` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeBufferAttribute` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeBufferAttribute` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUniformsGroup` (`Scripts/check-objc-api.swift`) | `TSWNodeUniformsGroup` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeShadowNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeShadowNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodePMREMNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodePMREMNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeFogNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeFogNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeEnvironmentNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeEnvironmentNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeLightInfo` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeLightInfo` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeLightsNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeLightsNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeValueNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeValueNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeOutputNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeOutputNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeMaterialOutputNode` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeMaterialOutputNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeProgram` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeProgram` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeShaderParameters` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeShaderParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeMaterialProperties` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeMaterialProperties` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeCachedProgram` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeCachedProgram` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeRenderFrame` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeRenderFrame` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodeSceneContext` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodeSceneContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLNodesHandler` (`Scripts/check-objc-api.swift`) | `TSWWebGLNodesHandler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeShaderStage` (`Scripts/check-objc-api.swift`) | `TSWNodeShaderStage` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUpdateType` (`Scripts/check-objc-api.swift`) | `TSWNodeUpdateType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeAccess` (`Scripts/check-objc-api.swift`) | `TSWNodeAccess` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeBuildStage` (`Scripts/check-objc-api.swift`) | `TSWNodeBuildStage` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeType` (`Scripts/check-objc-api.swift`) | `TSWNodeType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCompatibility` (`Scripts/check-objc-api.swift`) | `TSWCompatibility` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeError` (`Scripts/check-objc-api.swift`) | `TSWNodeError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeCode` (`Scripts/check-objc-api.swift`) | `TSWNodeCode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeFunctionInput` (`Scripts/check-objc-api.swift`) | `TSWNodeFunctionInput` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeVar` (`Scripts/check-objc-api.swift`) | `TSWNodeVar` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeVarying` (`Scripts/check-objc-api.swift`) | `TSWNodeVarying` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeAttribute` (`Scripts/check-objc-api.swift`) | `TSWNodeAttribute` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStructMember` (`Scripts/check-objc-api.swift`) | `TSWStructMember` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStructType` (`Scripts/check-objc-api.swift`) | `TSWStructType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeBuiltinUniforms` (`Scripts/check-objc-api.swift`) | `TSWNodeBuiltinUniforms` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUniformField` (`Scripts/check-objc-api.swift`) | `TSWNodeUniformField` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUniformLayout` (`Scripts/check-objc-api.swift`) | `TSWNodeUniformLayout` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUniformBinding` (`Scripts/check-objc-api.swift`) | `TSWNodeUniformBinding` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeTextureBinding` (`Scripts/check-objc-api.swift`) | `TSWNodeTextureBinding` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeShaderProgram` (`Scripts/check-objc-api.swift`) | `TSWNodeShaderProgram` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeCache` (`Scripts/check-objc-api.swift`) | `TSWNodeCache` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeFrame` (`Scripts/check-objc-api.swift`) | `TSWNodeFrame` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeFunction` (`Scripts/check-objc-api.swift`) | `TSWNodeFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeParser` (`Scripts/check-objc-api.swift`) | `TSWNodeParser` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeUniform` (`Scripts/check-objc-api.swift`) | `TSWNodeUniform` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNode` (`Scripts/check-objc-api.swift`) | `TSWNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeBuilder` (`Scripts/check-objc-api.swift`) | `TSWNodeBuilder` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNodeMaterial` (`Scripts/check-objc-api.swift`) | `TSWNodeMaterial` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshBasicNodeMaterial` (`Scripts/check-objc-api.swift`) | `TSWMeshBasicNodeMaterial` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTSL` (`Scripts/check-objc-api.swift`) | `TSWTSL` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsTransformValue` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsTransformValue` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaDocument` (`Scripts/check-objc-api.swift`) | `TSWColladaDocument` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAsset` (`Scripts/check-objc-api.swift`) | `TSWColladaAsset` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaLibrary` (`Scripts/check-objc-api.swift`) | `TSWColladaLibrary` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAnimation` (`Scripts/check-objc-api.swift`) | `TSWColladaAnimation` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAnimationSampler` (`Scripts/check-objc-api.swift`) | `TSWColladaAnimationSampler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAnimationChannel` (`Scripts/check-objc-api.swift`) | `TSWColladaAnimationChannel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAnimationClip` (`Scripts/check-objc-api.swift`) | `TSWColladaAnimationClip` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaController` (`Scripts/check-objc-api.swift`) | `TSWColladaController` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaSkin` (`Scripts/check-objc-api.swift`) | `TSWColladaSkin` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaJoints` (`Scripts/check-objc-api.swift`) | `TSWColladaJoints` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaVertexWeights` (`Scripts/check-objc-api.swift`) | `TSWColladaVertexWeights` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaVertexWeightInput` (`Scripts/check-objc-api.swift`) | `TSWColladaVertexWeightInput` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaImage` (`Scripts/check-objc-api.swift`) | `TSWColladaImage` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffect` (`Scripts/check-objc-api.swift`) | `TSWColladaEffect` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectProfileCommon` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectProfileCommon` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectSurface` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectSurface` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectSampler` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectSampler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectTechnique` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectTechnique` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectParameters` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaParserEffectParameter` (`Scripts/check-objc-api.swift`) | `TSWColladaParserEffectParameter` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectTexture` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectTransparent` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectTransparent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectParameterTexture` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectParameterTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectTextureTechnique` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectTextureTechnique` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectExtraTechniqueBump` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectExtraTechniqueBump` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectExtraTechniqueBumpTexture` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectExtraTechniqueBumpTexture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectExtra` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectExtra` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaEffectExtraTechnique` (`Scripts/check-objc-api.swift`) | `TSWColladaEffectExtraTechnique` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaMaterial` (`Scripts/check-objc-api.swift`) | `TSWColladaMaterial` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaCamera` (`Scripts/check-objc-api.swift`) | `TSWColladaCamera` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaCameraOptics` (`Scripts/check-objc-api.swift`) | `TSWColladaCameraOptics` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaCameraParameters` (`Scripts/check-objc-api.swift`) | `TSWColladaCameraParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaLight` (`Scripts/check-objc-api.swift`) | `TSWColladaLight` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaLightParameters` (`Scripts/check-objc-api.swift`) | `TSWColladaLightParameters` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaGeometry` (`Scripts/check-objc-api.swift`) | `TSWColladaGeometry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaParserSource` (`Scripts/check-objc-api.swift`) | `TSWColladaParserSource` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaGeometryPrimitive` (`Scripts/check-objc-api.swift`) | `TSWColladaGeometryPrimitive` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaPrimitiveInput` (`Scripts/check-objc-api.swift`) | `TSWColladaPrimitiveInput` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsJoint` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsJoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaJointLimits` (`Scripts/check-objc-api.swift`) | `TSWColladaJointLimits` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsModel` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsModel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsLink` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsLink` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsAttachment` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsAttachment` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsTransform` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsTransform` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaPhysicsModel` (`Scripts/check-objc-api.swift`) | `TSWColladaPhysicsModel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaPhysicsRigidBody` (`Scripts/check-objc-api.swift`) | `TSWColladaPhysicsRigidBody` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematicsScene` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematicsScene` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaBindJointAxis` (`Scripts/check-objc-api.swift`) | `TSWColladaBindJointAxis` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaNodeInstance` (`Scripts/check-objc-api.swift`) | `TSWColladaNodeInstance` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaTransformData` (`Scripts/check-objc-api.swift`) | `TSWColladaTransformData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaParserNode` (`Scripts/check-objc-api.swift`) | `TSWColladaParserNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaVisualScene` (`Scripts/check-objc-api.swift`) | `TSWColladaVisualScene` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaInterpolationInfo` (`Scripts/check-objc-api.swift`) | `TSWColladaInterpolationInfo` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaAnimationComponent` (`Scripts/check-objc-api.swift`) | `TSWColladaAnimationComponent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaMatrixKeyframe` (`Scripts/check-objc-api.swift`) | `TSWColladaMatrixKeyframe` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaSkinJoint` (`Scripts/check-objc-api.swift`) | `TSWColladaSkinJoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaSkinBuild` (`Scripts/check-objc-api.swift`) | `TSWColladaSkinBuild` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaControllerBuild` (`Scripts/check-objc-api.swift`) | `TSWColladaControllerBuild` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaGeometryBuild` (`Scripts/check-objc-api.swift`) | `TSWColladaGeometryBuild` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaTransformEntry` (`Scripts/check-objc-api.swift`) | `TSWColladaTransformEntry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaBoneBuild` (`Scripts/check-objc-api.swift`) | `TSWColladaBoneBuild` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaKinematics` (`Scripts/check-objc-api.swift`) | `TSWColladaKinematics` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaParser` (`Scripts/check-objc-api.swift`) | `TSWColladaParser` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColladaComposer` (`Scripts/check-objc-api.swift`) | `TSWColladaComposer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDRACOExporterError` (`Scripts/check-objc-api.swift`) | `TSWDRACOExporterError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDRACOLoaderError` (`Scripts/check-objc-api.swift`) | `TSWDRACOLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLTFError` (`Scripts/check-objc-api.swift`) | `TSWGLTFError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWJXLLoaderError` (`Scripts/check-objc-api.swift`) | `TSWJXLLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKTX2LoaderError` (`Scripts/check-objc-api.swift`) | `TSWKTX2LoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLoaderError` (`Scripts/check-objc-api.swift`) | `TSWLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshoptDecoderError` (`Scripts/check-objc-api.swift`) | `TSWMeshoptDecoderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSPZLoaderError` (`Scripts/check-objc-api.swift`) | `TSWSPZLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUltraHDRLoaderError` (`Scripts/check-objc-api.swift`) | `TSWUltraHDRLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVRMLLoaderError` (`Scripts/check-objc-api.swift`) | `TSWVRMLLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVTKLoaderError` (`Scripts/check-objc-api.swift`) | `TSWVTKLoaderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXRControllerModelFactoryError` (`Scripts/check-objc-api.swift`) | `TSWXRControllerModelFactoryError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCompressedTextureTexData` (`Scripts/check-objc-api.swift`) | `TSWCompressedTextureTexData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDataTextureTexData` (`Scripts/check-objc-api.swift`) | `TSWDataTextureTexData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDRACOExporterOptions` (`Scripts/check-objc-api.swift`) | `TSWDRACOExporterOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCountingSortOptions` (`Scripts/check-objc-api.swift`) | `TSWCountingSortOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBitonicSortOptions` (`Scripts/check-objc-api.swift`) | `TSWBitonicSortOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSVGStrokeStyle` (`Scripts/check-objc-api.swift`) | `TSWSVGStrokeStyle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextGeometryOptions` (`Scripts/check-objc-api.swift`) | `TSWTextGeometryOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAMFLoader` (`Scripts/check-objc-api.swift`) | `TSWAMFLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAnimationLoader` (`Scripts/check-objc-api.swift`) | `TSWAnimationLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAudioLoader` (`Scripts/check-objc-api.swift`) | `TSWAudioLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBufferGeometryLoader` (`Scripts/check-objc-api.swift`) | `TSWBufferGeometryLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCompressedTextureLoader` (`Scripts/check-objc-api.swift`) | `TSWCompressedTextureLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDDSLoader` (`Scripts/check-objc-api.swift`) | `TSWDDSLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKTXLoader` (`Scripts/check-objc-api.swift`) | `TSWKTXLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPVRLoader` (`Scripts/check-objc-api.swift`) | `TSWPVRLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCubeTextureLoader` (`Scripts/check-objc-api.swift`) | `TSWCubeTextureLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDataTextureLoader` (`Scripts/check-objc-api.swift`) | `TSWDataTextureLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTGALoader` (`Scripts/check-objc-api.swift`) | `TSWTGALoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTIFFLoader` (`Scripts/check-objc-api.swift`) | `TSWTIFFLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHDRLoader` (`Scripts/check-objc-api.swift`) | `TSWHDRLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRGBELoader` (`Scripts/check-objc-api.swift`) | `TSWRGBELoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRLoader` (`Scripts/check-objc-api.swift`) | `TSWEXRLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWHDRCubeTextureLoader` (`Scripts/check-objc-api.swift`) | `TSWHDRCubeTextureLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFileLoader` (`Scripts/check-objc-api.swift`) | `TSWFileLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFont` (`Scripts/check-objc-api.swift`) | `TSWFont` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFontLoader` (`Scripts/check-objc-api.swift`) | `TSWFontLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGCodeLoader` (`Scripts/check-objc-api.swift`) | `TSWGCodeLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGaussianSplatPLYLoader` (`Scripts/check-objc-api.swift`) | `TSWGaussianSplatPLYLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImageBitmapLoader` (`Scripts/check-objc-api.swift`) | `TSWImageBitmapLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImageLoader` (`Scripts/check-objc-api.swift`) | `TSWImageLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKMZLoader` (`Scripts/check-objc-api.swift`) | `TSWKMZLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLDrawLoader` (`Scripts/check-objc-api.swift`) | `TSWLDrawLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUT3dlLoader` (`Scripts/check-objc-api.swift`) | `TSWLUT3dlLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUTCubeLoader` (`Scripts/check-objc-api.swift`) | `TSWLUTCubeLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUTImageLoader` (`Scripts/check-objc-api.swift`) | `TSWLUTImageLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMD2Loader` (`Scripts/check-objc-api.swift`) | `TSWMD2Loader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMDDLoader` (`Scripts/check-objc-api.swift`) | `TSWMDDLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialLoader` (`Scripts/check-objc-api.swift`) | `TSWMaterialLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWObjectLoader` (`Scripts/check-objc-api.swift`) | `TSWObjectLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPCDLoader` (`Scripts/check-objc-api.swift`) | `TSWPCDLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPDBLoader` (`Scripts/check-objc-api.swift`) | `TSWPDBLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRhino3dmLoader` (`Scripts/check-objc-api.swift`) | `TSWRhino3dmLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSPLATLoader` (`Scripts/check-objc-api.swift`) | `TSWSPLATLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSVGLoader` (`Scripts/check-objc-api.swift`) | `TSWSVGLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTDSLoader` (`Scripts/check-objc-api.swift`) | `TSWTDSLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTTFLoader` (`Scripts/check-objc-api.swift`) | `TSWTTFLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextGeometry` (`Scripts/check-objc-api.swift`) | `TSWTextGeometry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWThreeMFLoader` (`Scripts/check-objc-api.swift`) | `TSWThreeMFLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDLoader` (`Scripts/check-objc-api.swift`) | `TSWUSDLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDZLoader` (`Scripts/check-objc-api.swift`) | `TSWUSDZLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVOXLoader` (`Scripts/check-objc-api.swift`) | `TSWVOXLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXYZLoader` (`Scripts/check-objc-api.swift`) | `TSWXYZLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMeshoptDecoder` (`Scripts/check-objc-api.swift`) | `TSWMeshoptDecoder` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDRACOExporter` (`Scripts/check-objc-api.swift`) | `TSWDRACOExporter` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGPGPUComputeNode` (`Scripts/check-objc-api.swift`) | `TSWGPGPUComputeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCountingSort` (`Scripts/check-objc-api.swift`) | `TSWCountingSort` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBitonicSort` (`Scripts/check-objc-api.swift`) | `TSWBitonicSort` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGaussianSplatUtils` (`Scripts/check-objc-api.swift`) | `TSWGaussianSplatUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLTF` (`Scripts/check-objc-api.swift`) | `TSWGLTF` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLTFParser` (`Scripts/check-objc-api.swift`) | `TSWGLTFParser` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLTFLoaderExtension` (`Scripts/check-objc-api.swift`) | `TSWGLTFLoaderExtension` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWGLTFGaussianSplatLoaderExtension` (`Scripts/check-objc-api.swift`) | `TSWGLTFGaussianSplatLoaderExtension` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXRButtonSessionRequest` (`Scripts/check-objc-api.swift`) | `TSWXRButtonSessionRequest` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXRButtonSessionOffer` (`Scripts/check-objc-api.swift`) | `TSWXRButtonSessionOffer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXRControllerProfileResolver` (`Scripts/check-objc-api.swift`) | `TSWXRControllerProfileResolver` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWXRControllerModelLoader` (`Scripts/check-objc-api.swift`) | `TSWXRControllerModelLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXArchiveError` (`Scripts/check-objc-api.swift`) | `TSWMaterialXArchiveError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXParseError` (`Scripts/check-objc-api.swift`) | `TSWMaterialXParseError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXLogCode` (`Scripts/check-objc-api.swift`) | `TSWMaterialXLogCode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXLogCodes` (`Scripts/check-objc-api.swift`) | `TSWMaterialXLogCodes` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXArchiveURIResolver` (`Scripts/check-objc-api.swift`) | `TSWMaterialXArchiveURIResolver` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXNodeResolver` (`Scripts/check-objc-api.swift`) | `TSWMaterialXNodeResolver` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXInterfaceValidator` (`Scripts/check-objc-api.swift`) | `TSWMaterialXInterfaceValidator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXUVSpaceFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXUVSpaceFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXTexcoordFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXTexcoordFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXGeomPropFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXGeomPropFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXTransformUVFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXTransformUVFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXHextileCoordFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXHextileCoordFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXHextileCoordResult` (`Scripts/check-objc-api.swift`) | `TSWMaterialXHextileCoordResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXHextileBlendFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXHextileBlendFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXMatrixInvertFunction` (`Scripts/check-objc-api.swift`) | `TSWMaterialXMatrixInvertFunction` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXCompileHandler` (`Scripts/check-objc-api.swift`) | `TSWMaterialXCompileHandler` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXNodeConverter` (`Scripts/check-objc-api.swift`) | `TSWMaterialXNodeConverter` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXSurfaceApply` (`Scripts/check-objc-api.swift`) | `TSWMaterialXSurfaceApply` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXTextureAddressModes` (`Scripts/check-objc-api.swift`) | `TSWMaterialXTextureAddressModes` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXLibraryNode` (`Scripts/check-objc-api.swift`) | `TSWMaterialXLibraryNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXParseOptions` (`Scripts/check-objc-api.swift`) | `TSWMaterialXParseOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXLoaderOptions` (`Scripts/check-objc-api.swift`) | `TSWMaterialXLoaderOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXParseResult` (`Scripts/check-objc-api.swift`) | `TSWMaterialXParseResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXCompileContext` (`Scripts/check-objc-api.swift`) | `TSWMaterialXCompileContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXScope` (`Scripts/check-objc-api.swift`) | `TSWMaterialXScope` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXNode` (`Scripts/check-objc-api.swift`) | `TSWMaterialXNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXDocument` (`Scripts/check-objc-api.swift`) | `TSWMaterialXDocument` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXNodeLibrary` (`Scripts/check-objc-api.swift`) | `TSWMaterialXNodeLibrary` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXSurfaceMapper` (`Scripts/check-objc-api.swift`) | `TSWMaterialXSurfaceMapper` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMaterialXLoader` (`Scripts/check-objc-api.swift`) | `TSWMaterialXLoader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSpecType` (`Scripts/check-objc-api.swift`) | `TSWSpecType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDAFieldValue` (`Scripts/check-objc-api.swift`) | `TSWUSDAFieldValue` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDAObject` (`Scripts/check-objc-api.swift`) | `TSWUSDAObject` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDATimeSamples` (`Scripts/check-objc-api.swift`) | `TSWUSDATimeSamples` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDASpecFields` (`Scripts/check-objc-api.swift`) | `TSWUSDASpecFields` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDASpec` (`Scripts/check-objc-api.swift`) | `TSWUSDASpec` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDAParsedData` (`Scripts/check-objc-api.swift`) | `TSWUSDAParsedData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDAParser` (`Scripts/check-objc-api.swift`) | `TSWUSDAParser` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDCParser` (`Scripts/check-objc-api.swift`) | `TSWUSDCParser` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUSDComposer` (`Scripts/check-objc-api.swift`) | `TSWUSDComposer` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRHeaderChannel` (`Scripts/check-objc-api.swift`) | `TSWEXRHeaderChannel` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRHeaderBox` (`Scripts/check-objc-api.swift`) | `TSWEXRHeaderBox` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWEXRHeader` (`Scripts/check-objc-api.swift`) | `TSWEXRHeader` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWImageBitmapOptions` (`Scripts/check-objc-api.swift`) | `TSWImageBitmapOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPackedSphericalHarmonicsBand` (`Scripts/check-objc-api.swift`) | `TSWPackedSphericalHarmonicsBand` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWKMZResult` (`Scripts/check-objc-api.swift`) | `TSWKMZResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUT3dlResult` (`Scripts/check-objc-api.swift`) | `TSWLUT3dlResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUTCubeResult` (`Scripts/check-objc-api.swift`) | `TSWLUTCubeResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLUTImageResult` (`Scripts/check-objc-api.swift`) | `TSWLUTImageResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMDDLoaderResult` (`Scripts/check-objc-api.swift`) | `TSWMDDLoaderResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPDBLoaderResult` (`Scripts/check-objc-api.swift`) | `TSWPDBLoaderResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSVGResult` (`Scripts/check-objc-api.swift`) | `TSWSVGResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTTFFontGlyph` (`Scripts/check-objc-api.swift`) | `TSWTTFFontGlyph` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTTFFontBoundingBox` (`Scripts/check-objc-api.swift`) | `TSWTTFFontBoundingBox` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTTFFontData` (`Scripts/check-objc-api.swift`) | `TSWTTFFontData` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVOXResult` (`Scripts/check-objc-api.swift`) | `TSWVOXResult` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWInputNode` (`Scripts/check-objc-api.swift`) | `TSWInputNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWConstNode` (`Scripts/check-objc-api.swift`) | `TSWConstNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFloatNode` (`Scripts/check-objc-api.swift`) | `TSWFloatNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWIntNode` (`Scripts/check-objc-api.swift`) | `TSWIntNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUIntNode` (`Scripts/check-objc-api.swift`) | `TSWUIntNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBoolNode` (`Scripts/check-objc-api.swift`) | `TSWBoolNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWColorNode` (`Scripts/check-objc-api.swift`) | `TSWColorNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMatrix3Node` (`Scripts/check-objc-api.swift`) | `TSWMatrix3Node` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMatrix4Node` (`Scripts/check-objc-api.swift`) | `TSWMatrix4Node` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVector2Node` (`Scripts/check-objc-api.swift`) | `TSWVector2Node` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVector3Node` (`Scripts/check-objc-api.swift`) | `TSWVector3Node` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVector4Node` (`Scripts/check-objc-api.swift`) | `TSWVector4Node` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformGroupNode` (`Scripts/check-objc-api.swift`) | `TSWUniformGroupNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformGroups` (`Scripts/check-objc-api.swift`) | `TSWUniformGroups` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUniformNode` (`Scripts/check-objc-api.swift`) | `TSWUniformNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVarNode` (`Scripts/check-objc-api.swift`) | `TSWVarNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAssignNode` (`Scripts/check-objc-api.swift`) | `TSWAssignNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVaryingNode` (`Scripts/check-objc-api.swift`) | `TSWVaryingNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWConvertNode` (`Scripts/check-objc-api.swift`) | `TSWConvertNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTempNode` (`Scripts/check-objc-api.swift`) | `TSWTempNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPropertyNode` (`Scripts/check-objc-api.swift`) | `TSWPropertyNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWParameterNode` (`Scripts/check-objc-api.swift`) | `TSWParameterNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBypassNode` (`Scripts/check-objc-api.swift`) | `TSWBypassNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStackNode` (`Scripts/check-objc-api.swift`) | `TSWStackNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWContextNode` (`Scripts/check-objc-api.swift`) | `TSWContextNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSubBuildNode` (`Scripts/check-objc-api.swift`) | `TSWSubBuildNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStructTypeNode` (`Scripts/check-objc-api.swift`) | `TSWStructTypeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWStructNode` (`Scripts/check-objc-api.swift`) | `TSWStructNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOutputStructNode` (`Scripts/check-objc-api.swift`) | `TSWOutputStructNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWAttributeNode` (`Scripts/check-objc-api.swift`) | `TSWAttributeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWVertexColorNode` (`Scripts/check-objc-api.swift`) | `TSWVertexColorNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWTextureNode` (`Scripts/check-objc-api.swift`) | `TSWTextureNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWUVNode` (`Scripts/check-objc-api.swift`) | `TSWUVNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPositionNode` (`Scripts/check-objc-api.swift`) | `TSWPositionNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWNormalNode` (`Scripts/check-objc-api.swift`) | `TSWNormalNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFrontFacingNode` (`Scripts/check-objc-api.swift`) | `TSWFrontFacingNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCameraNode` (`Scripts/check-objc-api.swift`) | `TSWCameraNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWModelNode` (`Scripts/check-objc-api.swift`) | `TSWModelNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOperatorNode` (`Scripts/check-objc-api.swift`) | `TSWOperatorNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMathNode` (`Scripts/check-objc-api.swift`) | `TSWMathNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWConditionalNode` (`Scripts/check-objc-api.swift`) | `TSWConditionalNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWSplitNode` (`Scripts/check-objc-api.swift`) | `TSWSplitNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMemberNode` (`Scripts/check-objc-api.swift`) | `TSWMemberNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWLoopNode` (`Scripts/check-objc-api.swift`) | `TSWLoopNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWIfNode` (`Scripts/check-objc-api.swift`) | `TSWIfNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWExpressionNode` (`Scripts/check-objc-api.swift`) | `TSWExpressionNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWDiscardNode` (`Scripts/check-objc-api.swift`) | `TSWDiscardNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCodeNode` (`Scripts/check-objc-api.swift`) | `TSWCodeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFunctionNode` (`Scripts/check-objc-api.swift`) | `TSWFunctionNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWFunctionCallNode` (`Scripts/check-objc-api.swift`) | `TSWFunctionCallNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWBufferAttributeNode` (`Scripts/check-objc-api.swift`) | `TSWBufferAttributeNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRaymarchingBoxSample` (`Scripts/check-objc-api.swift`) | `TSWRaymarchingBoxSample` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRaymarchingBoxNode` (`Scripts/check-objc-api.swift`) | `TSWRaymarchingBoxNode` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCanvas` (`Scripts/check-objc-api.swift`) | `TSWMetalCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPoint` (`Scripts/check-objc-api.swift`) | `TSWMetalPoint` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalModifiers` (`Scripts/check-objc-api.swift`) | `TSWMetalModifiers` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPointerButton` (`Scripts/check-objc-api.swift`) | `TSWMetalPointerButton` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalGestureKind` (`Scripts/check-objc-api.swift`) | `TSWMetalGestureKind` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPointerEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalPointerEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalKeyEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalKeyEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalScrollEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalScrollEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalGestureEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalGestureEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalViewEvent` (`Scripts/check-objc-api.swift`) | `TSWMetalViewEvent` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCaptureError` (`Scripts/check-objc-api.swift`) | `TSWMetalCaptureError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalBinaryArchiveError` (`Scripts/check-objc-api.swift`) | `TSWMetalBinaryArchiveError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingError` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRenderError` (`Scripts/check-objc-api.swift`) | `TSWMetalRenderError` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDisplayTraits` (`Scripts/check-objc-api.swift`) | `TSWMetalDisplayTraits` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameMetrics` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameMetrics` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameMetricsRecorder` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameMetricsRecorder` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDeviceCapabilitiesThreadgroupSize` (`Scripts/check-objc-api.swift`) | `TSWMetalDeviceCapabilitiesThreadgroupSize` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalDeviceCapabilities` (`Scripts/check-objc-api.swift`) | `TSWMetalDeviceCapabilities` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalReadback` (`Scripts/check-objc-api.swift`) | `TSWMetalReadback` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalCubeRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWMetalCubeRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalFrameCapture` (`Scripts/check-objc-api.swift`) | `TSWMetalFrameCapture` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalHeapAllocator` (`Scripts/check-objc-api.swift`) | `TSWMetalHeapAllocator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalPipelineArchive` (`Scripts/check-objc-api.swift`) | `TSWMetalPipelineArchive` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingRay` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingRay` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingHit` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingHit` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingInstance` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingInstance` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRayTracingScene` (`Scripts/check-objc-api.swift`) | `TSWMetalRayTracingScene` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWMetalRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalAppLifecycle` (`Scripts/check-objc-api.swift`) | `TSWMetalAppLifecycle` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWCAMetalLayerCanvas` (`Scripts/check-objc-api.swift`) | `TSWCAMetalLayerCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMTKViewCanvas` (`Scripts/check-objc-api.swift`) | `TSWMTKViewCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWOffscreenMetalCanvas` (`Scripts/check-objc-api.swift`) | `TSWOffscreenMetalCanvas` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPlatformMetalView` (`Scripts/check-objc-api.swift`) | `TSWPlatformMetalView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPMREMGeneratorFromSceneOptions` (`Scripts/check-objc-api.swift`) | `TSWPMREMGeneratorFromSceneOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWPMREMGenerator` (`Scripts/check-objc-api.swift`) | `TSWPMREMGenerator` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderChunk` (`Scripts/check-objc-api.swift`) | `TSWShaderChunk` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderLibEntry` (`Scripts/check-objc-api.swift`) | `TSWShaderLibEntry` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShaderLib` (`Scripts/check-objc-api.swift`) | `TSWShaderLib` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShadowMapType` (`Scripts/check-objc-api.swift`) | `TSWShadowMapType` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWShadowMapConfig` (`Scripts/check-objc-api.swift`) | `TSWShadowMapConfig` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWToneMapping` (`Scripts/check-objc-api.swift`) | `TSWToneMapping` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWClippingContext` (`Scripts/check-objc-api.swift`) | `TSWClippingContext` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWRenderTargetOptions` (`Scripts/check-objc-api.swift`) | `TSWRenderTargetOptions` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLCubeRenderTarget` (`Scripts/check-objc-api.swift`) | `TSWWebGLCubeRenderTarget` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWWebGLUtils` (`Scripts/check-objc-api.swift`) | `TSWWebGLUtils` | `ThreeObjC` | done | Objective-C facade for public Swift API type |
| `TSWMetalView` (`Scripts/check-objc-api.swift`) | `TSWMetalView` | `ThreeObjC` | done | Objective-C facade for public Swift API type |

| `XMLNode` (`examples/jsm/loaders/ColladaLoader.js`) | `XMLNode` | `ThreeLoaders` | done | Native XML fallback type for platforms without FoundationXML |

| `XMLElement` (`examples/jsm/loaders/ColladaLoader.js`) | `XMLElement` | `ThreeLoaders` | done | Native XML fallback type for platforms without FoundationXML |

| `XMLDocument` (`examples/jsm/loaders/ColladaLoader.js`) | `XMLDocument` | `ThreeLoaders` | done | Native XML fallback type for platforms without FoundationXML |

| `XMLNodeKind` (`examples/jsm/loaders/ColladaLoader.js`) | `XMLNodeKind` | `ThreeLoaders` | done | Native XML fallback type for platforms without FoundationXML |

| `TSWXMLNode` (`examples/jsm/loaders/ColladaLoader.js`) | `TSWXMLNode` | `ThreeObjC` | done | Native XML fallback type for platforms without FoundationXML |

| `TSWXMLElement` (`examples/jsm/loaders/ColladaLoader.js`) | `TSWXMLElement` | `ThreeObjC` | done | Native XML fallback type for platforms without FoundationXML |

| `TSWXMLDocument` (`examples/jsm/loaders/ColladaLoader.js`) | `TSWXMLDocument` | `ThreeObjC` | done | Native XML fallback type for platforms without FoundationXML |

| `TSWXMLNodeKind` (`examples/jsm/loaders/ColladaLoader.js`) | `TSWXMLNodeKind` | `ThreeObjC` | done | Native XML fallback type for platforms without FoundationXML |

| `Options` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `Options` | `ThreeSwift` | done | Native parity implementation type |
| `SceneOptimizerError` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `SceneOptimizerError` | `ThreeSwift` | done | Native parity implementation type |
| `disposeMeshes` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `disposeMeshes` | `ThreeSwift` | done | Native parity implementation type |
| `removeEmptyNodes` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `removeEmptyNodes` | `ThreeSwift` | done | Native parity implementation type |
| `scene` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `scene` | `ThreeSwift` | done | Native parity implementation type |
| `toBatchedMesh` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `toBatchedMesh` | `ThreeSwift` | done | Native parity implementation type |
| `toInstancingMesh` (`examples/jsm/loaders/DRACOLoader.js`, `examples/jsm/exporters/EXRExporter.js`) | `toInstancingMesh` | `ThreeSwift` | done | Native parity implementation type |

| `ArrayElementNode` (`three/src/nodes/*`) | `ArrayElementNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `ArrayNode` (`three/src/nodes/*`) | `ArrayNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `BRDF_EON` (`three/src/nodes/*`) | `BRDF_EON` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `BRDF_GGX` (`three/src/nodes/*`) | `BRDF_GGX` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `BRDF_Lambert` (`three/src/nodes/*`) | `BRDF_Lambert` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `BitcastNode` (`three/src/nodes/*`) | `BitcastNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `BitcountNode` (`three/src/nodes/*`) | `BitcountNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `D_GGX` (`three/src/nodes/*`) | `D_GGX` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `D_GGX_Anisotropic` (`three/src/nodes/*`) | `D_GGX_Anisotropic` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `EON_DirectionalAlbedo` (`three/src/nodes/*`) | `EON_DirectionalAlbedo` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `F_Schlick` (`three/src/nodes/*`) | `F_Schlick` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `LTC_Evaluate` (`three/src/nodes/*`) | `LTC_Evaluate` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `LTC_Evaluate_Volume` (`three/src/nodes/*`) | `LTC_Evaluate_Volume` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `LTC_Uv` (`three/src/nodes/*`) | `LTC_Uv` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `MaterialReferenceNode` (`three/src/nodes/*`) | `MaterialReferenceNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `NodeMaterialInstance` (`three/src/nodes/*`) | `NodeMaterialInstance` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `NodeMaterialInstanceError` (`three/src/nodes/*`) | `NodeMaterialInstanceError` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `PackFloatNode` (`three/src/nodes/*`) | `PackFloatNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `RotateNode` (`three/src/nodes/*`) | `RotateNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `Schlick_to_F0` (`three/src/nodes/*`) | `Schlick_to_F0` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `UnpackFloatNode` (`three/src/nodes/*`) | `UnpackFloatNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `V_GGX_SmithCorrelated` (`three/src/nodes/*`) | `V_GGX_SmithCorrelated` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `V_GGX_SmithCorrelated_Anisotropic` (`three/src/nodes/*`) | `V_GGX_SmithCorrelated_Anisotropic` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `ViewportDepthTextureNode` (`three/src/nodes/*`) | `ViewportDepthTextureNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `aNode` (`three/src/nodes/*`) | `aNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `acesFilmicToneMapping` (`three/src/nodes/*`) | `acesFilmicToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `agxToneMapping` (`three/src/nodes/*`) | `agxToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `alphaTestNode` (`three/src/nodes/*`) | `alphaTestNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `aoNode` (`three/src/nodes/*`) | `aoNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `array` (`three/src/nodes/*`) | `array` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `bitcast` (`three/src/nodes/*`) | `bitcast` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `blendBurn` (`three/src/nodes/*`) | `blendBurn` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `blendColor` (`three/src/nodes/*`) | `blendColor` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `blendDodge` (`three/src/nodes/*`) | `blendDodge` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `blendOverlay` (`three/src/nodes/*`) | `blendOverlay` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `blendScreen` (`three/src/nodes/*`) | `blendScreen` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `buildShaderProgram` (`three/src/nodes/*`) | `buildShaderProgram` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `cdl` (`three/src/nodes/*`) | `cdl` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `checker` (`three/src/nodes/*`) | `checker` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `cineonToneMapping` (`three/src/nodes/*`) | `cineonToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `clone` (`three/src/nodes/*`) | `clone` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `colorNode` (`three/src/nodes/*`) | `colorNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `colorSpaceToWorking` (`three/src/nodes/*`) | `colorSpaceToWorking` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `contextNode` (`three/src/nodes/*`) | `contextNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `conversionType` (`three/src/nodes/*`) | `conversionType` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `convertColorSpace` (`three/src/nodes/*`) | `convertColorSpace` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `count` (`three/src/nodes/*`) | `count` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `countLeadingZeros` (`three/src/nodes/*`) | `countLeadingZeros` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `countOneBits` (`three/src/nodes/*`) | `countOneBits` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `countTrailingZeros` (`three/src/nodes/*`) | `countTrailingZeros` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `defaultFramebuffer` (`three/src/nodes/*`) | `defaultFramebuffer` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `directPointLight` (`three/src/nodes/*`) | `directPointLight` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `dot4I8Packed` (`three/src/nodes/*`) | `dot4I8Packed` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `dot4U8Packed` (`three/src/nodes/*`) | `dot4U8Packed` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `encoding` (`three/src/nodes/*`) | `encoding` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `equirectDirection` (`three/src/nodes/*`) | `equirectDirection` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `equirectUV` (`three/src/nodes/*`) | `equirectUV` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `floatBitsToInt` (`three/src/nodes/*`) | `floatBitsToInt` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `floatBitsToUint` (`three/src/nodes/*`) | `floatBitsToUint` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `fragmentNode` (`three/src/nodes/*`) | `fragmentNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `gain` (`three/src/nodes/*`) | `gain` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `generateMipmaps` (`three/src/nodes/*`) | `generateMipmaps` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getDistanceAttenuation` (`three/src/nodes/*`) | `getDistanceAttenuation` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getElementType` (`three/src/nodes/*`) | `getElementType` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getHash` (`three/src/nodes/*`) | `getHash` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getOrder` (`three/src/nodes/*`) | `getOrder` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getScreenPosition` (`three/src/nodes/*`) | `getScreenPosition` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getScreenPositionFromClip` (`three/src/nodes/*`) | `getScreenPositionFromClip` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getShIrradianceAt` (`three/src/nodes/*`) | `getShIrradianceAt` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `getTextureForReference` (`three/src/nodes/*`) | `getTextureForReference` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `grayscale` (`three/src/nodes/*`) | `grayscale` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `hue` (`three/src/nodes/*`) | `hue` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `indexNode` (`three/src/nodes/*`) | `indexNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `inputType` (`three/src/nodes/*`) | `inputType` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `instanceValue` (`three/src/nodes/*`) | `instanceValue` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `intBitsToFloat` (`three/src/nodes/*`) | `intBitsToFloat` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `interleavedGradientNoise` (`three/src/nodes/*`) | `interleavedGradientNoise` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isArrayElementNode` (`three/src/nodes/*`) | `isArrayElementNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isArrayNode` (`three/src/nodes/*`) | `isArrayNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isBitcastNode` (`three/src/nodes/*`) | `isBitcastNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isBitcountNode` (`three/src/nodes/*`) | `isBitcountNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isMaterialReferenceNode` (`three/src/nodes/*`) | `isMaterialReferenceNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isNodeMaterialInstance` (`three/src/nodes/*`) | `isNodeMaterialInstance` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isOutputTextureNode` (`three/src/nodes/*`) | `isOutputTextureNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isPackFloatNode` (`three/src/nodes/*`) | `isPackFloatNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isRotateNode` (`three/src/nodes/*`) | `isRotateNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `isUnpackFloatNode` (`three/src/nodes/*`) | `isUnpackFloatNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `layout` (`three/src/nodes/*`) | `layout` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `linearToneMapping` (`three/src/nodes/*`) | `linearToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `logarithmicDepthToViewZ` (`three/src/nodes/*`) | `logarithmicDepthToViewZ` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `luminance` (`three/src/nodes/*`) | `luminance` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `maskNode` (`three/src/nodes/*`) | `maskNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `materialReference` (`three/src/nodes/*`) | `materialReference` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `method` (`three/src/nodes/*`) | `method` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `neutralToneMapping` (`three/src/nodes/*`) | `neutralToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `nodeMaterial` (`three/src/nodes/*`) | `nodeMaterial` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `nodeObject` (`three/src/nodes/*`) | `nodeObject` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `nodeObjectAssignable` (`three/src/nodes/*`) | `nodeObjectAssignable` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `normalNode` (`three/src/nodes/*`) | `normalNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `opacityNode` (`three/src/nodes/*`) | `opacityNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `orthographicDepthToViewZ` (`three/src/nodes/*`) | `orthographicDepthToViewZ` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `oscSawtooth` (`three/src/nodes/*`) | `oscSawtooth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `oscSine` (`three/src/nodes/*`) | `oscSine` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `oscSquare` (`three/src/nodes/*`) | `oscSquare` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `oscTriangle` (`three/src/nodes/*`) | `oscTriangle` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `pack4xI8` (`three/src/nodes/*`) | `pack4xI8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `pack4xI8Clamp` (`three/src/nodes/*`) | `pack4xI8Clamp` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `pack4xU8` (`three/src/nodes/*`) | `pack4xU8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `pack4xU8Clamp` (`three/src/nodes/*`) | `pack4xU8Clamp` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packHalf2x16` (`three/src/nodes/*`) | `packHalf2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packNormalToRGB` (`three/src/nodes/*`) | `packNormalToRGB` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packSnorm2x16` (`three/src/nodes/*`) | `packSnorm2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packSnorm4x8` (`three/src/nodes/*`) | `packSnorm4x8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packUnorm2x16` (`three/src/nodes/*`) | `packUnorm2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `packUnorm4x8` (`three/src/nodes/*`) | `packUnorm4x8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `parabola` (`three/src/nodes/*`) | `parabola` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `pcurve` (`three/src/nodes/*`) | `pcurve` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `perspectiveDepthToViewZ` (`three/src/nodes/*`) | `perspectiveDepthToViewZ` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `positionNode` (`three/src/nodes/*`) | `positionNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `posterize` (`three/src/nodes/*`) | `posterize` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `premultiplyAlpha` (`three/src/nodes/*`) | `premultiplyAlpha` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `property` (`three/src/nodes/*`) | `property` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `referenceNode` (`three/src/nodes/*`) | `referenceNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `reinhardToneMapping` (`three/src/nodes/*`) | `reinhardToneMapping` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `remap` (`three/src/nodes/*`) | `remap` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `remapClamp` (`three/src/nodes/*`) | `remapClamp` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `rotate` (`three/src/nodes/*`) | `rotate` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `rotateUV` (`three/src/nodes/*`) | `rotateUV` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `rotationNode` (`three/src/nodes/*`) | `rotationNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `sRGBTransferEOTF` (`three/src/nodes/*`) | `sRGBTransferEOTF` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `sRGBTransferOETF` (`three/src/nodes/*`) | `sRGBTransferOETF` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `saturation` (`three/src/nodes/*`) | `saturation` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `setOrder` (`three/src/nodes/*`) | `setOrder` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `sinc` (`three/src/nodes/*`) | `sinc` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `spherizeUV` (`three/src/nodes/*`) | `spherizeUV` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `spritesheetUV` (`three/src/nodes/*`) | `spritesheetUV` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `uintBitsToFloat` (`three/src/nodes/*`) | `uintBitsToFloat` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `uintNode` (`three/src/nodes/*`) | `uintNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `uniformType` (`three/src/nodes/*`) | `uniformType` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpack4xI8` (`three/src/nodes/*`) | `unpack4xI8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpack4xU8` (`three/src/nodes/*`) | `unpack4xU8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackHalf2x16` (`three/src/nodes/*`) | `unpackHalf2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackNormal` (`three/src/nodes/*`) | `unpackNormal` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackRGBToNormal` (`three/src/nodes/*`) | `unpackRGBToNormal` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackSnorm2x16` (`three/src/nodes/*`) | `unpackSnorm2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackSnorm4x8` (`three/src/nodes/*`) | `unpackSnorm4x8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackUnorm2x16` (`three/src/nodes/*`) | `unpackUnorm2x16` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpackUnorm4x8` (`three/src/nodes/*`) | `unpackUnorm4x8` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `unpremultiplyAlpha` (`three/src/nodes/*`) | `unpremultiplyAlpha` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `updateReference` (`three/src/nodes/*`) | `updateReference` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `valueNode` (`three/src/nodes/*`) | `valueNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `values` (`three/src/nodes/*`) | `values` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `vectorNode` (`three/src/nodes/*`) | `vectorNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `vertexNode` (`three/src/nodes/*`) | `vertexNode` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `vibrance` (`three/src/nodes/*`) | `vibrance` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewZToLogarithmicDepth` (`three/src/nodes/*`) | `viewZToLogarithmicDepth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewZToOrthographicDepth` (`three/src/nodes/*`) | `viewZToOrthographicDepth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewZToPerspectiveDepth` (`three/src/nodes/*`) | `viewZToPerspectiveDepth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewZToReversedOrthographicDepth` (`three/src/nodes/*`) | `viewZToReversedOrthographicDepth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewZToReversedPerspectiveDepth` (`three/src/nodes/*`) | `viewZToReversedPerspectiveDepth` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewportDepthTexture` (`three/src/nodes/*`) | `viewportDepthTexture` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewportMipTexture` (`three/src/nodes/*`) | `viewportMipTexture` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `viewportTexture` (`three/src/nodes/*`) | `viewportTexture` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `vogelDiskSample` (`three/src/nodes/*`) | `vogelDiskSample` | `ThreeNodes` | done | Native TSL parity node/function/type |
| `workingToColorSpace` (`three/src/nodes/*`) | `workingToColorSpace` | `ThreeNodes` | done | Native TSL parity node/function/type |

| `TSWArrayNode` (`Scripts/check-objc-api.swift`) | `TSWArrayNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWArrayElementNode` (`Scripts/check-objc-api.swift`) | `TSWArrayElementNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWBitcastNode` (`Scripts/check-objc-api.swift`) | `TSWBitcastNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWBitcountNode` (`Scripts/check-objc-api.swift`) | `TSWBitcountNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWMaterialReferenceNode` (`Scripts/check-objc-api.swift`) | `TSWMaterialReferenceNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWNodeMaterialInstance` (`Scripts/check-objc-api.swift`) | `TSWNodeMaterialInstance` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWNodeMaterialInstanceError` (`Scripts/check-objc-api.swift`) | `TSWNodeMaterialInstanceError` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWPackFloatNode` (`Scripts/check-objc-api.swift`) | `TSWPackFloatNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWRotateNode` (`Scripts/check-objc-api.swift`) | `TSWRotateNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWUnpackFloatNode` (`Scripts/check-objc-api.swift`) | `TSWUnpackFloatNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWViewportTextureNode` (`Scripts/check-objc-api.swift`) | `TSWViewportTextureNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `TSWViewportDepthTextureNode` (`Scripts/check-objc-api.swift`) | `TSWViewportDepthTextureNode` | `ThreeObjC` | done | Objective-C facade for TSL parity type |

| `src/nodes/gpgpu` compute nodes | `ComputeNode`, `computeKernel`, `compute`, `compute(dispatchSize:)`, `gridSize` | `ThreeNodes` | done | Native compute dispatch and Metal compute program generation |
| `src/nodes/gpgpu/WorkgroupInfoNode.js` | `WorkgroupInfoNode`, `WorkgroupInfoElementNode`, `workgroupArray` | `ThreeNodes` | done | Workgroup shared arrays with atomic option |
| `src/nodes/gpgpu/AtomicFunctionNode.js` | `AtomicFunctionNode`, `atomicLoad`, `atomicStore`, `atomicAdd`, `atomicSub`, `atomicMax`, `atomicMin`, `atomicAnd`, `atomicOr`, `atomicXor` | `ThreeNodes` | done | Storage and workgroup atomics |
| `src/nodes/gpgpu/BarrierNode.js` | `BarrierNode`, `workgroupBarrier`, `storageBarrier`, `textureBarrier` | `ThreeNodes` | done | Workgroup, storage, and texture barriers |
| `src/nodes/gpgpu/ComputeBuiltinNode.js` | `ComputeBuiltinNode`, `localId`, `workgroupId`, `globalId`, `numWorkgroups`, `subgroupSize` | `ThreeNodes` | done | Compute builtins |
| `src/nodes/core/IndexNode.js` | `IndexNode`, `instanceIndex`, `invocationLocalIndex`, `invocationSubgroupIndex`, `subgroupIndex` | `ThreeNodes` | done | Compute invocation indices |
| `src/nodes/gpgpu/SubgroupFunctionNode.js` | `SubgroupFunctionNode`, `subgroupAdd`, `subgroupMul`, `subgroupMin`, `subgroupMax`, `subgroupAnd`, `subgroupOr`, `subgroupXor`, `subgroupInclusiveAdd`, `subgroupExclusiveAdd`, `subgroupElect`, `subgroupBallot`, `subgroupBroadcast`, `subgroupShuffle`, `subgroupAll`, `subgroupAny`, `subgroupBroadcastFirst` | `ThreeNodes` | done | Subgroup reductions, scans, broadcast, shuffle, ballot, and predicates |
| `src/nodes/accessors/StorageBufferNode.js` | `StorageBufferNode`, `StorageArrayElementNode`, `StorageBufferAttribute`, `instancedArray`, `attributeArray`, `storage` | `ThreeNodes` | done | Storage buffer nodes and backing attributes |
| `src/nodes/accessors/StorageTextureNode.js` | `StorageTexture`, `StorageTextureNode`, `storageTexture`, `textureStore` | `ThreeNodes` | done | Storage texture nodes, loads, stores, and barriers |
| Compute program and reference support | `NodeComputeProgram`, `NodeComputeStorageBufferBinding`, `NodeComputeStorageTextureBinding`, `ComputeBindingDescription`, `ComputeNodeError`, `ComputeCPUExecutor` | `ThreeNodes` | done | Metal program description and CPU reference interpreter |
| `TSWComputeNode`, `TSWStorageBufferNode`, `TSWStorageTexture`, `TSWWorkgroupInfoNode`, `TSWAtomicFunctionNode`, `TSWBarrierNode`, `TSWComputeBuiltinNode`, `TSWIndexNode`, `TSWSubgroupFunctionNode`, `TSWComputeCPUExecutor` | Objective-C facades | `ThreeObjC` | done | Objective-C compute facade surface |

| `AtomicFunctionNode` (`three/src/nodes/*`) | `AtomicFunctionNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `BarrierNode` (`three/src/nodes/*`) | `BarrierNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `ComputeBindingDescription` (`three/src/nodes/*`) | `ComputeBindingDescription` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `ComputeBuiltinNode` (`three/src/nodes/*`) | `ComputeBuiltinNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `ComputeCPUExecutor` (`three/src/nodes/*`) | `ComputeCPUExecutor` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `ComputeNode` (`three/src/nodes/*`) | `ComputeNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `ComputeNodeError` (`three/src/nodes/*`) | `ComputeNodeError` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `IndexNode` (`three/src/nodes/*`) | `IndexNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `NodeComputeProgram` (`three/src/nodes/*`) | `NodeComputeProgram` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `NodeComputeStorageBufferBinding` (`three/src/nodes/*`) | `NodeComputeStorageBufferBinding` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `NodeComputeStorageTextureBinding` (`three/src/nodes/*`) | `NodeComputeStorageTextureBinding` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `NodeLibrary` (`three/src/nodes/*`) | `NodeLibrary` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `NodeMaterialObserver` (`three/src/nodes/*`) | `NodeMaterialObserver` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `Scope` (`three/src/nodes/*`) | `Scope` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `StorageArrayElementNode` (`three/src/nodes/*`) | `StorageArrayElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `StorageBufferAttribute` (`three/src/nodes/*`) | `StorageBufferAttribute` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `StorageBufferNode` (`three/src/nodes/*`) | `StorageBufferNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `StorageTexture` (`three/src/nodes/*`) | `StorageTexture` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `StorageTextureNode` (`three/src/nodes/*`) | `StorageTextureNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `SubgroupFunctionNode` (`three/src/nodes/*`) | `SubgroupFunctionNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWAtomicFunctionNode` (`three/src/nodes/*`) | `TSWAtomicFunctionNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWBarrierNode` (`three/src/nodes/*`) | `TSWBarrierNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWComputeBindingDescription` (`three/src/nodes/*`) | `TSWComputeBindingDescription` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWComputeBuiltinNode` (`three/src/nodes/*`) | `TSWComputeBuiltinNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWComputeCPUExecutor` (`three/src/nodes/*`) | `TSWComputeCPUExecutor` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWComputeNode` (`three/src/nodes/*`) | `TSWComputeNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWComputeNodeError` (`three/src/nodes/*`) | `TSWComputeNodeError` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWIndexNode` (`three/src/nodes/*`) | `TSWIndexNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeComputeProgram` (`three/src/nodes/*`) | `TSWNodeComputeProgram` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeComputeStorageBufferBinding` (`three/src/nodes/*`) | `TSWNodeComputeStorageBufferBinding` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeComputeStorageTextureBinding` (`three/src/nodes/*`) | `TSWNodeComputeStorageTextureBinding` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeLibrary` (`three/src/nodes/*`) | `TSWNodeLibrary` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeMaterialObserver` (`three/src/nodes/*`) | `TSWNodeMaterialObserver` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWNodeViewportFramebufferProvider` (`three/src/nodes/*`) | `TSWNodeViewportFramebufferProvider` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWStorageArrayElementNode` (`three/src/nodes/*`) | `TSWStorageArrayElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWStorageBufferAttribute` (`three/src/nodes/*`) | `TSWStorageBufferAttribute` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWStorageBufferNode` (`three/src/nodes/*`) | `TSWStorageBufferNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWStorageTexture` (`three/src/nodes/*`) | `TSWStorageTexture` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWStorageTextureNode` (`three/src/nodes/*`) | `TSWStorageTextureNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWSubgroupFunctionNode` (`three/src/nodes/*`) | `TSWSubgroupFunctionNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWWorkgroupInfoElementNode` (`three/src/nodes/*`) | `TSWWorkgroupInfoElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `TSWWorkgroupInfoNode` (`three/src/nodes/*`) | `TSWWorkgroupInfoNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `WorkgroupInfoElementNode` (`three/src/nodes/*`) | `WorkgroupInfoElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `WorkgroupInfoNode` (`three/src/nodes/*`) | `WorkgroupInfoNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `access` (`three/src/nodes/*`) | `access` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `addMaterial` (`three/src/nodes/*`) | `addMaterial` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `addToneMapping` (`three/src/nodes/*`) | `addToneMapping` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicAdd` (`three/src/nodes/*`) | `atomicAdd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicAnd` (`three/src/nodes/*`) | `atomicAnd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicFunc` (`three/src/nodes/*`) | `atomicFunc` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicLoad` (`three/src/nodes/*`) | `atomicLoad` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicMax` (`three/src/nodes/*`) | `atomicMax` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicMin` (`three/src/nodes/*`) | `atomicMin` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicOr` (`three/src/nodes/*`) | `atomicOr` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicStore` (`three/src/nodes/*`) | `atomicStore` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicSub` (`three/src/nodes/*`) | `atomicSub` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `atomicXor` (`three/src/nodes/*`) | `atomicXor` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `attribute` (`three/src/nodes/*`) | `attribute` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `attributeArray` (`three/src/nodes/*`) | `attributeArray` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `bNode` (`three/src/nodes/*`) | `bNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `binding` (`three/src/nodes/*`) | `binding` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `bitNot` (`three/src/nodes/*`) | `bitNot` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `bufferCount` (`three/src/nodes/*`) | `bufferCount` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `bufferType` (`three/src/nodes/*`) | `bufferType` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `buildComputeProgram` (`three/src/nodes/*`) | `buildComputeProgram` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `buildProgram` (`three/src/nodes/*`) | `buildProgram` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `builtinName` (`three/src/nodes/*`) | `builtinName` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `byteStride` (`three/src/nodes/*`) | `byteStride` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `bytes` (`three/src/nodes/*`) | `bytes` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `compute` (`three/src/nodes/*`) | `compute` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `computeKernel` (`three/src/nodes/*`) | `computeKernel` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `containsNode` (`three/src/nodes/*`) | `containsNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `descriptionValue` (`three/src/nodes/*`) | `descriptionValue` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `dispatchSize` (`three/src/nodes/*`) | `dispatchSize` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `dispatchWorkgroups` (`three/src/nodes/*`) | `dispatchWorkgroups` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `drawIndex` (`three/src/nodes/*`) | `drawIndex` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `element` (`three/src/nodes/*`) | `element` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `elementType` (`three/src/nodes/*`) | `elementType` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `errors` (`three/src/nodes/*`) | `errors` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `executeCPU` (`three/src/nodes/*`) | `executeCPU` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `executeOnCPU` (`three/src/nodes/*`) | `executeOnCPU` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `float32Values` (`three/src/nodes/*`) | `float32Values` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `fromMaterial` (`three/src/nodes/*`) | `fromMaterial` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `functionName` (`three/src/nodes/*`) | `functionName` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `getBuiltinName` (`three/src/nodes/*`) | `getBuiltinName` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `getInputType` (`three/src/nodes/*`) | `getInputType` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `getMaterialNodeClass` (`three/src/nodes/*`) | `getMaterialNodeClass` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `getToneMappingFunction` (`three/src/nodes/*`) | `getToneMappingFunction` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `globalId` (`three/src/nodes/*`) | `globalId` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `gridSize` (`three/src/nodes/*`) | `gridSize` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `hasAnimation` (`three/src/nodes/*`) | `hasAnimation` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `hasNode` (`three/src/nodes/*`) | `hasNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `index` (`three/src/nodes/*`) | `index` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `instancedArray` (`three/src/nodes/*`) | `instancedArray` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `int32Values` (`three/src/nodes/*`) | `int32Values` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `invocationLocalIndex` (`three/src/nodes/*`) | `invocationLocalIndex` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `invocationSubgroupIndex` (`three/src/nodes/*`) | `invocationSubgroupIndex` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isAtomic` (`three/src/nodes/*`) | `isAtomic` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isAtomicFunctionNode` (`three/src/nodes/*`) | `isAtomicFunctionNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isBarrierNode` (`three/src/nodes/*`) | `isBarrierNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isComputeNode` (`three/src/nodes/*`) | `isComputeNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isStorageArrayElementNode` (`three/src/nodes/*`) | `isStorageArrayElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isStorageBufferNode` (`three/src/nodes/*`) | `isStorageBufferNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isStorageInstancedBufferAttribute` (`three/src/nodes/*`) | `isStorageInstancedBufferAttribute` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isStorageTexture` (`three/src/nodes/*`) | `isStorageTexture` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isStorageTextureNode` (`three/src/nodes/*`) | `isStorageTextureNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isWorkgroupInfoElementNode` (`three/src/nodes/*`) | `isWorkgroupInfoElementNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `isWorkgroupInfoNode` (`three/src/nodes/*`) | `isWorkgroupInfoNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `library` (`three/src/nodes/*`) | `library` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `localId` (`three/src/nodes/*`) | `localId` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `mipLevel` (`three/src/nodes/*`) | `mipLevel` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `name` (`three/src/nodes/*`) | `name` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `numWorkgroups` (`three/src/nodes/*`) | `numWorkgroups` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `observer` (`three/src/nodes/*`) | `observer` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `onInit` (`three/src/nodes/*`) | `onInit` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `onInitFunction` (`three/src/nodes/*`) | `onInitFunction` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `packUniformBytes` (`three/src/nodes/*`) | `packUniformBytes` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `pointerNode` (`three/src/nodes/*`) | `pointerNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `readWord` (`three/src/nodes/*`) | `readWord` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `refreshUniforms` (`three/src/nodes/*`) | `refreshUniforms` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `renderId` (`three/src/nodes/*`) | `renderId` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `replaceBytes` (`three/src/nodes/*`) | `replaceBytes` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `samplerEnabled` (`three/src/nodes/*`) | `samplerEnabled` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `scope` (`three/src/nodes/*`) | `scope` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setAccess` (`three/src/nodes/*`) | `setAccess` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setAtomic` (`three/src/nodes/*`) | `setAtomic` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setBuiltinName` (`three/src/nodes/*`) | `setBuiltinName` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setMipLevel` (`three/src/nodes/*`) | `setMipLevel` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setName` (`three/src/nodes/*`) | `setName` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setSampler` (`three/src/nodes/*`) | `setSampler` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setScope` (`three/src/nodes/*`) | `setScope` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `setSize` (`three/src/nodes/*`) | `setSize` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `shiftLeft` (`three/src/nodes/*`) | `shiftLeft` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `shiftRight` (`three/src/nodes/*`) | `shiftRight` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storage` (`three/src/nodes/*`) | `storage` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageBarrier` (`three/src/nodes/*`) | `storageBarrier` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageBufferNode` (`three/src/nodes/*`) | `storageBufferNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageBuffers` (`three/src/nodes/*`) | `storageBuffers` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageHeight` (`three/src/nodes/*`) | `storageHeight` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageTexture` (`three/src/nodes/*`) | `storageTexture` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageTextures` (`three/src/nodes/*`) | `storageTextures` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storageWidth` (`three/src/nodes/*`) | `storageWidth` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `store` (`three/src/nodes/*`) | `store` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `storeNode` (`three/src/nodes/*`) | `storeNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupAdd` (`three/src/nodes/*`) | `subgroupAdd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupAll` (`three/src/nodes/*`) | `subgroupAll` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupAnd` (`three/src/nodes/*`) | `subgroupAnd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupAny` (`three/src/nodes/*`) | `subgroupAny` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupBallot` (`three/src/nodes/*`) | `subgroupBallot` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupBroadcast` (`three/src/nodes/*`) | `subgroupBroadcast` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupBroadcastFirst` (`three/src/nodes/*`) | `subgroupBroadcastFirst` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupElect` (`three/src/nodes/*`) | `subgroupElect` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupExclusiveAdd` (`three/src/nodes/*`) | `subgroupExclusiveAdd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupExclusiveMul` (`three/src/nodes/*`) | `subgroupExclusiveMul` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupInclusiveAdd` (`three/src/nodes/*`) | `subgroupInclusiveAdd` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupInclusiveMul` (`three/src/nodes/*`) | `subgroupInclusiveMul` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupIndex` (`three/src/nodes/*`) | `subgroupIndex` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupMax` (`three/src/nodes/*`) | `subgroupMax` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupMin` (`three/src/nodes/*`) | `subgroupMin` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupMul` (`three/src/nodes/*`) | `subgroupMul` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupOr` (`three/src/nodes/*`) | `subgroupOr` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupShuffle` (`three/src/nodes/*`) | `subgroupShuffle` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupShuffleDown` (`three/src/nodes/*`) | `subgroupShuffleDown` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupShuffleUp` (`three/src/nodes/*`) | `subgroupShuffleUp` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupShuffleXor` (`three/src/nodes/*`) | `subgroupShuffleXor` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupSize` (`three/src/nodes/*`) | `subgroupSize` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `subgroupXor` (`three/src/nodes/*`) | `subgroupXor` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `texels` (`three/src/nodes/*`) | `texels` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `texture` (`three/src/nodes/*`) | `texture` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `textureBarrier` (`three/src/nodes/*`) | `textureBarrier` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `textureStore` (`three/src/nodes/*`) | `textureStore` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `toAtomic` (`three/src/nodes/*`) | `toAtomic` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `toReadOnly` (`three/src/nodes/*`) | `toReadOnly` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `toReadWrite` (`three/src/nodes/*`) | `toReadWrite` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `toWriteOnly` (`three/src/nodes/*`) | `toWriteOnly` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `uint32Values` (`three/src/nodes/*`) | `uint32Values` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `uniformLayout` (`three/src/nodes/*`) | `uniformLayout` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `uniforms` (`three/src/nodes/*`) | `uniforms` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `usesSubgroups` (`three/src/nodes/*`) | `usesSubgroups` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `value` (`three/src/nodes/*`) | `value` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `version` (`three/src/nodes/*`) | `version` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `vertexIndex` (`three/src/nodes/*`) | `vertexIndex` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `workgroupArray` (`three/src/nodes/*`) | `workgroupArray` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `workgroupBarrier` (`three/src/nodes/*`) | `workgroupBarrier` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `workgroupId` (`three/src/nodes/*`) | `workgroupId` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `workgroupInfoNode` (`three/src/nodes/*`) | `workgroupInfoNode` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `workgroupSize` (`three/src/nodes/*`) | `workgroupSize` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
| `writeWord` (`three/src/nodes/*`) | `writeWord` | `ThreeSwift` | done | Native TSL compute/viewport/material library parity API |
