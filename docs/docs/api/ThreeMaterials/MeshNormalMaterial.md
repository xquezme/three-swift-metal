---
title: "MeshNormalMaterial"
sidebar_label: "MeshNormalMaterial"
description: "A material that maps normals to colors."
---

```swift title="Declaration"
open class MeshNormalMaterial: Material
```

A material that maps normals to colors.

```js
const material = new THREE.MeshNormalMaterial( { wireframe: true } );
```

```swift
let material = MeshNormalMaterial(parameters: .init(wireframe: true))
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

Constructor parameters for the material.

#### Properties

##### name

```swift title="Declaration"
public var name: String = ""
/// The blending parameter.
```

The name parameter.

##### blending

```swift title="Declaration"
public var blending: Blending = NormalBlending
```

##### side

```swift title="Declaration"
public var side: Side = FrontSide
```

The side parameter.

##### vertexColors

```swift title="Declaration"
public var vertexColors: Bool = false
```

The vertexColors parameter.

##### opacity

```swift title="Declaration"
public var opacity: CGFloat = 1
```

The opacity parameter.

##### transparent

```swift title="Declaration"
public var transparent: Bool = false
```

The transparent parameter.

##### alphaHash

```swift title="Declaration"
public var alphaHash: Bool = false
```

The alphaHash parameter.

##### alphaTest

```swift title="Declaration"
public var alphaTest: CGFloat = 0
```

The alphaTest parameter.

##### blendSrc

```swift title="Declaration"
public var blendSrc: BlendFactor = SrcAlphaFactor
```

The blendSrc parameter.

##### blendDst

```swift title="Declaration"
public var blendDst: BlendFactor = OneMinusSrcAlphaFactor
```

The blendDst parameter.

##### blendEquation

```swift title="Declaration"
public var blendEquation: BlendEquation = AddEquation
```

The blendEquation parameter.

##### blendSrcAlpha

```swift title="Declaration"
public var blendSrcAlpha: BlendFactor? = nil
```

The blendSrcAlpha parameter.

##### blendDstAlpha

```swift title="Declaration"
public var blendDstAlpha: BlendFactor? = nil
```

The blendDstAlpha parameter.

##### blendEquationAlpha

```swift title="Declaration"
public var blendEquationAlpha: BlendEquation? = nil
```

The blendEquationAlpha parameter.

##### blendColor

```swift title="Declaration"
public var blendColor: Color = Color(0, 0, 0)
```

##### blendAlpha

```swift title="Declaration"
public var blendAlpha: CGFloat = 0
```

The blendAlpha parameter.

##### depthFunc

```swift title="Declaration"
public var depthFunc: DepthFunc = LessEqualDepth
```

The depthFunc parameter.

##### depthTest

```swift title="Declaration"
public var depthTest: Bool = true
```

The depthTest parameter.

##### depthWrite

```swift title="Declaration"
public var depthWrite: Bool = true
```

The depthWrite parameter.

##### stencilWriteMask

```swift title="Declaration"
public var stencilWriteMask: Int = 0xff
```

The stencilWriteMask parameter.

##### stencilFunc

```swift title="Declaration"
public var stencilFunc: StencilFunc = AlwaysStencilFunc
```

The stencilFunc parameter.

##### stencilRef

```swift title="Declaration"
public var stencilRef: Int = 0
```

The stencilRef parameter.

##### stencilFuncMask

```swift title="Declaration"
public var stencilFuncMask: Int = 0xff
```

The stencilFuncMask parameter.

##### stencilFail

```swift title="Declaration"
public var stencilFail: StencilOp = KeepStencilOp
```

The stencilFail parameter.

##### stencilZFail

```swift title="Declaration"
public var stencilZFail: StencilOp = KeepStencilOp
```

The stencilZFail parameter.

##### stencilZPass

```swift title="Declaration"
public var stencilZPass: StencilOp = KeepStencilOp
```

The stencilZPass parameter.

##### stencilWrite

```swift title="Declaration"
public var stencilWrite: Bool = false
```

The stencilWrite parameter.

##### clippingPlanes

```swift title="Declaration"
public var clippingPlanes: [Plane]? = nil
```

The clippingPlanes parameter.

##### clipIntersection

```swift title="Declaration"
public var clipIntersection: Bool = false
```

The clipIntersection parameter.

##### clipShadows

```swift title="Declaration"
public var clipShadows: Bool = false
```

The clipShadows parameter.

##### shadowSide

```swift title="Declaration"
public var shadowSide: Side? = nil
```

The shadowSide parameter.

##### colorWrite

```swift title="Declaration"
public var colorWrite: Bool = true
```

The colorWrite parameter.

##### precision

```swift title="Declaration"
public var precision: Precision? = nil
```

The precision parameter.

##### polygonOffset

```swift title="Declaration"
public var polygonOffset: Bool = false
```

The polygonOffset parameter.

##### polygonOffsetFactor

```swift title="Declaration"
public var polygonOffsetFactor: CGFloat = 0
```

The polygonOffsetFactor parameter.

##### polygonOffsetUnits

```swift title="Declaration"
public var polygonOffsetUnits: CGFloat = 0
```

The polygonOffsetUnits parameter.

##### dithering

```swift title="Declaration"
public var dithering: Bool = false
```

The dithering parameter.

##### alphaToCoverage

```swift title="Declaration"
public var alphaToCoverage: Bool = false
```

The alphaToCoverage parameter.

##### premultipliedAlpha

```swift title="Declaration"
public var premultipliedAlpha: Bool = false
```

The premultipliedAlpha parameter.

##### forceSinglePass

```swift title="Declaration"
public var forceSinglePass: Bool = false
```

The forceSinglePass parameter.

##### allowOverride

```swift title="Declaration"
public var allowOverride: Bool = true
```

The allowOverride parameter.

##### visible

```swift title="Declaration"
public var visible: Bool = true
```

The visible parameter.

##### toneMapped

```swift title="Declaration"
public var toneMapped: Bool = true
```

The toneMapped parameter.

##### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

The userData parameter.

##### defines

```swift title="Declaration"
public var defines: [String: String] = [:]
```

The defines parameter.

##### bumpMap

```swift title="Declaration"
public var bumpMap: Texture? = nil
```

The bumpMap parameter.

##### bumpScale

```swift title="Declaration"
public var bumpScale: CGFloat = 1
```

The bumpScale parameter.

##### normalMap

```swift title="Declaration"
public var normalMap: Texture? = nil
```

The normalMap parameter.

##### normalMapType

```swift title="Declaration"
public var normalMapType: NormalMapType = TangentSpaceNormalMap
```

The normalMapType parameter.

##### normalScale

```swift title="Declaration"
public var normalScale: Vector2 = Vector2(1, 1)
```

The normalScale parameter.

##### displacementMap

```swift title="Declaration"
public var displacementMap: Texture? = nil
```

The displacementMap parameter.

##### displacementScale

```swift title="Declaration"
public var displacementScale: CGFloat = 1
```

The displacementScale parameter.

##### displacementBias

```swift title="Declaration"
public var displacementBias: CGFloat = 0
```

The displacementBias parameter.

##### wireframe

```swift title="Declaration"
public var wireframe: Bool = false
```

The wireframe parameter.

##### wireframeLinewidth

```swift title="Declaration"
public var wireframeLinewidth: CGFloat = 1
```

The wireframeLinewidth parameter.

##### flatShading

```swift title="Declaration"
public var flatShading: Bool = false
```

The flatShading parameter.

## Initializers

### init

```swift title="Declaration"
public convenience init(parameters: Parameters)
```

Creates a material with the given parameters.

## Properties

### bumpMap

```swift title="Declaration"
public var bumpMap: Texture? = nil
```

The bump map texture.

### bumpScale

```swift title="Declaration"
public var bumpScale: CGFloat = 1
```

How much the bump map affects the material.

### normalMap

```swift title="Declaration"
public var normalMap: Texture? = nil
```

The normal map texture.

### normalMapType

```swift title="Declaration"
public var normalMapType: NormalMapType = TangentSpaceNormalMap
```

The coordinate space of the normal map.

### normalScale

```swift title="Declaration"
public var normalScale: Vector2 = Vector2(1, 1)
```

How much the normal map affects the surface.

### displacementMap

```swift title="Declaration"
public var displacementMap: Texture? = nil
```

The displacement map texture.

### displacementScale

```swift title="Declaration"
public var displacementScale: CGFloat = 1
```

How much the displacement map affects the mesh.

### displacementBias

```swift title="Declaration"
public var displacementBias: CGFloat = 0
```

The offset of the displacement values.

### wireframe

```swift title="Declaration"
public var wireframe: Bool = false
```

Whether the geometry is rendered as a wireframe.

### wireframeLinewidth

```swift title="Declaration"
public var wireframeLinewidth: CGFloat = 1
```

The wireframe line thickness.

### flatShading

```swift title="Declaration"
public var flatShading: Bool = false
```

Whether flat shading is used.

## Methods

### setValues

```swift title="Declaration"
public func setValues(_ parameters: Parameters)
```

Applies the given parameter values to this material.

### copy

```swift title="Declaration"
public override func copy(_ source: Material) -> Self
```

Copies values from the given material to this instance.

### toJSON

```swift title="Declaration"
public override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Serializes the material into the given metadata context.

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self
```

Deserializes material values from the given JSON dictionary.

Defined in `Sources/ThreeMaterials/Basic/MeshNormalMaterial.swift` and module `ThreeMaterials`.

