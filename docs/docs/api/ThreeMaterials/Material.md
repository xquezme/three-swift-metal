---
title: "Material"
sidebar_label: "Material"
description: "Abstract base class for materials."
---

```swift title="Declaration"
open class Material: EventDispatcher
```

Abstract base class for materials.

Materials define the appearance of renderable 3D objects.

```js
const material = new THREE.Material();
material.opacity = 0.5;
```

```swift
let material = Material()
material.opacity = 0.5
```

## Initializers

### init

```swift title="Declaration"
public required override init()
```

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The ID of the material.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the material.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the material.

### type

```swift title="Declaration"
public var type: String = "Material"
```

The type used for serialization and type detection.

### blending

```swift title="Declaration"
public var blending: Blending = NormalBlending
```

The blending mode of the material.

### side

```swift title="Declaration"
public var side: Side = FrontSide
```

Which side of faces is rendered.

### vertexColors

```swift title="Declaration"
public var vertexColors: Bool = false
```

Whether vertex colors are used.

### opacity

```swift title="Declaration"
public var opacity: CGFloat = 1
```

The opacity of the material, from `0` (transparent) to `1` (opaque).

### transparent

```swift title="Declaration"
public var transparent: Bool = false
```

Whether the material is transparent.

### alphaHash

```swift title="Declaration"
public var alphaHash: Bool = false
```

Whether alpha-hashed transparency is enabled.

### blendSrc

```swift title="Declaration"
public var blendSrc: BlendFactor = SrcAlphaFactor
```

The source blend factor used for custom blending.

### blendDst

```swift title="Declaration"
public var blendDst: BlendFactor = OneMinusSrcAlphaFactor
```

The destination blend factor used for custom blending.

### blendEquation

```swift title="Declaration"
public var blendEquation: BlendEquation = AddEquation
```

The blend equation used for custom blending.

### blendSrcAlpha

```swift title="Declaration"
public var blendSrcAlpha: BlendFactor?
```

The source alpha blend factor, or `nil` to use `blendSrc`.

### blendDstAlpha

```swift title="Declaration"
public var blendDstAlpha: BlendFactor?
```

The destination alpha blend factor, or `nil` to use `blendDst`.

### blendEquationAlpha

```swift title="Declaration"
public var blendEquationAlpha: BlendEquation?
```

The alpha blend equation, or `nil` to use `blendEquation`.

### blendColor

```swift title="Declaration"
public var blendColor: Color = Color(0, 0, 0)
```

The RGB value of the constant blend color.

### blendAlpha

```swift title="Declaration"
public var blendAlpha: CGFloat = 0
```

The alpha value of the constant blend color.

### depthFunc

```swift title="Declaration"
public var depthFunc: DepthFunc = LessEqualDepth
```

The depth comparison function.

### depthTest

```swift title="Declaration"
public var depthTest: Bool = true
```

Whether the depth test is enabled.

### depthWrite

```swift title="Declaration"
public var depthWrite: Bool = true
```

Whether the material writes to the depth buffer.

### stencilWriteMask

```swift title="Declaration"
public var stencilWriteMask: Int = 0xff
```

The bit mask used when writing to the stencil buffer.

### stencilFunc

```swift title="Declaration"
public var stencilFunc: StencilFunc = AlwaysStencilFunc
```

The stencil comparison function.

### stencilRef

```swift title="Declaration"
public var stencilRef: Int = 0
```

The value used for stencil comparisons and operations.

### stencilFuncMask

```swift title="Declaration"
public var stencilFuncMask: Int = 0xff
```

The bit mask used when comparing against the stencil buffer.

### stencilFail

```swift title="Declaration"
public var stencilFail: StencilOp = KeepStencilOp
```

The stencil operation when the comparison fails.

### stencilZFail

```swift title="Declaration"
public var stencilZFail: StencilOp = KeepStencilOp
```

The stencil operation when the comparison passes but the depth test fails.

### stencilZPass

```swift title="Declaration"
public var stencilZPass: StencilOp = KeepStencilOp
```

The stencil operation when both the comparison and depth test pass.

### stencilWrite

```swift title="Declaration"
public var stencilWrite: Bool = false
```

Whether stencil operations are enabled.

### clippingPlanes

```swift title="Declaration"
public var clippingPlanes: [Plane]?
```

User-defined clipping planes in world space.

### clipIntersection

```swift title="Declaration"
public var clipIntersection: Bool = false
```

Whether clipping keeps only the intersection of clipping planes.

### clipShadows

```swift title="Declaration"
public var clipShadows: Bool = false
```

Whether shadows are clipped by the material's clipping planes.

### shadowSide

```swift title="Declaration"
public var shadowSide: Side?
```

Which side of faces casts shadows, or `nil` to derive it from `side`.

### colorWrite

```swift title="Declaration"
public var colorWrite: Bool = true
```

Whether the material's color is written to the color buffer.

### precision

```swift title="Declaration"
public var precision: Precision?
```

An optional shader precision override.

### polygonOffset

```swift title="Declaration"
public var polygonOffset: Bool = false
```

Whether polygon offset is enabled.

### polygonOffsetFactor

```swift title="Declaration"
public var polygonOffsetFactor: CGFloat = 0
```

The factor multiplied by an implementation-specific polygon offset value.

### polygonOffsetUnits

```swift title="Declaration"
public var polygonOffsetUnits: CGFloat = 0
```

The constant polygon offset value.

### dithering

```swift title="Declaration"
public var dithering: Bool = false
```

Whether dithering is applied to the output color.

### alphaToCoverage

```swift title="Declaration"
public var alphaToCoverage: Bool = false
```

Whether alpha-to-coverage is enabled.

### premultipliedAlpha

```swift title="Declaration"
public var premultipliedAlpha: Bool = false
```

Whether the alpha value is premultiplied.

### forceSinglePass

```swift title="Declaration"
public var forceSinglePass: Bool = false
```

Whether double-sided transparent materials render in a single pass.

### allowOverride

```swift title="Declaration"
public var allowOverride: Bool = true
```

Whether the material may be overridden by a scene override material.

### visible

```swift title="Declaration"
public var visible: Bool = true
```

Whether objects using the material are visible.

### toneMapped

```swift title="Declaration"
public var toneMapped: Bool = true
```

Whether the material is rendered with the renderer's tone mapping.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Custom data attached to the material.

### defines

```swift title="Declaration"
public var defines: [String: String] = [:]
```

Shader preprocessor definitions keyed by name.

### version

```swift title="Declaration"
open var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true` or shader-affecting state changes.

### alphaTest

```swift title="Declaration"
public var alphaTest: CGFloat
```

The alpha threshold below which fragments are discarded.

### onBeforeCompile

```swift title="Declaration"
public var onBeforeCompile: (@MainActor (inout ShaderSource) -> Void)?
```

An optional callback invoked before a shader program is compiled.

### onBeforeRender

```swift title="Declaration"
public var onBeforeRender: (@MainActor (Any?, Any?, Any?, Any?, Any?, Any?) -> Void)?
```

An optional callback invoked before an object is rendered.

### onBuild

```swift title="Declaration"
public var onBuild: (@MainActor () -> Void)?
```

An optional callback invoked when the renderer builds the material pipeline.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Whether the material needs recompilation.

Setting this to `true` increments `version`.

## Methods

### customProgramCacheKey

```swift title="Declaration"
open func customProgramCacheKey() -> String
```

Returns a program cache key for the material's custom shader setup.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the material into a JSON-compatible dictionary.

### toJSON (2)

```swift title="Declaration"
open func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Serializes the material into the given metadata context.

### fromJSON

```swift title="Declaration"
open func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self
```

Deserializes material values from the given JSON dictionary.

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new material with copied values from this instance.

### copy

```swift title="Declaration"
open func copy(_ source: Material) -> Self
```

Copies values from the given material to this instance.

### dispose

```swift title="Declaration"
open func dispose()
```

Dispatches a `dispose` event for GPU resources associated with this material.

Defined in `Sources/ThreeMaterials/Core/Material.swift` and module `ThreeMaterials`.

