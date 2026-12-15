---
title: "MeshMatcapMaterial"
sidebar_label: "MeshMatcapMaterial"
description: "A material shaded by a matcap texture."
---

```swift title="Declaration"
open class MeshMatcapMaterial: Material
```

A material shaded by a matcap texture.

```js
const material = new THREE.MeshMatcapMaterial( { matcap: texture } );
```

```swift
let material = MeshMatcapMaterial(parameters: .init(matcap: texture))
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

Constructor parameters for the material.

#### Initializers

##### init

```swift title="Declaration"
public init(
    name: String = "",
    blending: Blending = NormalBlending,
    side: Side = FrontSide,
    vertexColors: Bool = false,
    opacity: Float = 1,
    transparent: Bool = false,
    alphaHash: Bool = false,
    alphaTest: Float = 0,
    blendSrc: BlendFactor = SrcAlphaFactor,
    blendDst: BlendFactor = OneMinusSrcAlphaFactor,
    blendEquation: BlendEquation = AddEquation,
    blendSrcAlpha: BlendFactor? = nil,
    blendDstAlpha: BlendFactor? = nil,
    blendEquationAlpha: BlendEquation? = nil,
    blendColor: any MaterialColorConvertible = Color(0, 0, 0),
    blendAlpha: Float = 0,
    depthFunc: DepthFunc = LessEqualDepth,
    depthTest: Bool = true,
    depthWrite: Bool = true,
    stencilWriteMask: Int = 0xff,
    stencilFunc: StencilFunc = AlwaysStencilFunc,
    stencilRef: Int = 0,
    stencilFuncMask: Int = 0xff,
    stencilFail: StencilOp = KeepStencilOp,
    stencilZFail: StencilOp = KeepStencilOp,
    stencilZPass: StencilOp = KeepStencilOp,
    stencilWrite: Bool = false,
    clippingPlanes: [Plane]? = nil,
    clipIntersection: Bool = false,
    clipShadows: Bool = false,
    shadowSide: Side? = nil,
    colorWrite: Bool = true,
    precision: Precision? = nil,
    polygonOffset: Bool = false,
    polygonOffsetFactor: Float = 0,
    polygonOffsetUnits: Float = 0,
    dithering: Bool = false,
    alphaToCoverage: Bool = false,
    premultipliedAlpha: Bool = false,
    forceSinglePass: Bool = false,
```

Creates parameters with the given values.

#### Properties

##### name

```swift title="Declaration"
public var name: String
```

The name parameter.

##### blending

```swift title="Declaration"
public var blending: Blending
```

The blending parameter.

##### side

```swift title="Declaration"
public var side: Side
```

The side parameter.

##### vertexColors

```swift title="Declaration"
public var vertexColors: Bool
```

The vertexColors parameter.

##### opacity

```swift title="Declaration"
public var opacity: Float
```

The opacity parameter.

##### transparent

```swift title="Declaration"
public var transparent: Bool
```

The transparent parameter.

##### alphaHash

```swift title="Declaration"
public var alphaHash: Bool
```

The alphaHash parameter.

##### alphaTest

```swift title="Declaration"
public var alphaTest: Float
```

The alphaTest parameter.

##### blendSrc

```swift title="Declaration"
public var blendSrc: BlendFactor
```

The blendSrc parameter.

##### blendDst

```swift title="Declaration"
public var blendDst: BlendFactor
```

The blendDst parameter.

##### blendEquation

```swift title="Declaration"
public var blendEquation: BlendEquation
```

The blendEquation parameter.

##### blendSrcAlpha

```swift title="Declaration"
public var blendSrcAlpha: BlendFactor?
```

The blendSrcAlpha parameter.

##### blendDstAlpha

```swift title="Declaration"
public var blendDstAlpha: BlendFactor?
```

The blendDstAlpha parameter.

##### blendEquationAlpha

```swift title="Declaration"
public var blendEquationAlpha: BlendEquation?
```

The blendEquationAlpha parameter.

##### blendColor

```swift title="Declaration"
public var blendColor: Color
```

The blendColor parameter.

##### blendAlpha

```swift title="Declaration"
public var blendAlpha: Float
```

The blendAlpha parameter.

##### depthFunc

```swift title="Declaration"
public var depthFunc: DepthFunc
```

The depthFunc parameter.

##### depthTest

```swift title="Declaration"
public var depthTest: Bool
```

The depthTest parameter.

##### depthWrite

```swift title="Declaration"
public var depthWrite: Bool
```

The depthWrite parameter.

##### stencilWriteMask

```swift title="Declaration"
public var stencilWriteMask: Int
```

The stencilWriteMask parameter.

##### stencilFunc

```swift title="Declaration"
public var stencilFunc: StencilFunc
```

The stencilFunc parameter.

##### stencilRef

```swift title="Declaration"
public var stencilRef: Int
```

The stencilRef parameter.

##### stencilFuncMask

```swift title="Declaration"
public var stencilFuncMask: Int
```

The stencilFuncMask parameter.

##### stencilFail

```swift title="Declaration"
public var stencilFail: StencilOp
```

The stencilFail parameter.

##### stencilZFail

```swift title="Declaration"
public var stencilZFail: StencilOp
```

The stencilZFail parameter.

##### stencilZPass

```swift title="Declaration"
public var stencilZPass: StencilOp
```

The stencilZPass parameter.

##### stencilWrite

```swift title="Declaration"
public var stencilWrite: Bool
```

The stencilWrite parameter.

##### clippingPlanes

```swift title="Declaration"
public var clippingPlanes: [Plane]?
```

The clippingPlanes parameter.

##### clipIntersection

```swift title="Declaration"
public var clipIntersection: Bool
```

The clipIntersection parameter.

##### clipShadows

```swift title="Declaration"
public var clipShadows: Bool
```

The clipShadows parameter.

##### shadowSide

```swift title="Declaration"
public var shadowSide: Side?
```

The shadowSide parameter.

##### colorWrite

```swift title="Declaration"
public var colorWrite: Bool
```

The colorWrite parameter.

##### precision

```swift title="Declaration"
public var precision: Precision?
```

The precision parameter.

##### polygonOffset

```swift title="Declaration"
public var polygonOffset: Bool
```

The polygonOffset parameter.

##### polygonOffsetFactor

```swift title="Declaration"
public var polygonOffsetFactor: Float
```

The polygonOffsetFactor parameter.

##### polygonOffsetUnits

```swift title="Declaration"
public var polygonOffsetUnits: Float
```

The polygonOffsetUnits parameter.

##### dithering

```swift title="Declaration"
public var dithering: Bool
```

The dithering parameter.

##### alphaToCoverage

```swift title="Declaration"
public var alphaToCoverage: Bool
```

The alphaToCoverage parameter.

##### premultipliedAlpha

```swift title="Declaration"
public var premultipliedAlpha: Bool
```

The premultipliedAlpha parameter.

##### forceSinglePass

```swift title="Declaration"
public var forceSinglePass: Bool
```

The forceSinglePass parameter.

##### allowOverride

```swift title="Declaration"
public var allowOverride: Bool
```

The allowOverride parameter.

##### visible

```swift title="Declaration"
public var visible: Bool
```

The visible parameter.

##### toneMapped

```swift title="Declaration"
public var toneMapped: Bool
```

The toneMapped parameter.

##### userData

```swift title="Declaration"
public var userData: [String: Any]
```

The userData parameter.

##### defines

```swift title="Declaration"
public var defines: [String: String]
```

The defines parameter.

##### color

```swift title="Declaration"
public var color: Color
```

The color parameter.

##### matcap

```swift title="Declaration"
public var matcap: Texture?
```

The matcap parameter.

##### map

```swift title="Declaration"
public var map: Texture?
```

The map parameter.

##### bumpMap

```swift title="Declaration"
public var bumpMap: Texture?
```

The bumpMap parameter.

##### bumpScale

```swift title="Declaration"
public var bumpScale: Float
```

The bumpScale parameter.

##### normalMap

```swift title="Declaration"
public var normalMap: Texture?
```

The normalMap parameter.

##### normalMapType

```swift title="Declaration"
public var normalMapType: NormalMapType
```

The normalMapType parameter.

##### normalScale

```swift title="Declaration"
public var normalScale: Vector2
```

The normalScale parameter.

##### displacementMap

```swift title="Declaration"
public var displacementMap: Texture?
```

The displacementMap parameter.

##### displacementScale

```swift title="Declaration"
public var displacementScale: Float
```

The displacementScale parameter.

##### displacementBias

```swift title="Declaration"
public var displacementBias: Float
```

The displacementBias parameter.

##### alphaMap

```swift title="Declaration"
public var alphaMap: Texture?
```

The alphaMap parameter.

##### wireframe

```swift title="Declaration"
public var wireframe: Bool
```

The wireframe parameter.

##### wireframeLinewidth

```swift title="Declaration"
public var wireframeLinewidth: Float
```

The wireframeLinewidth parameter.

##### flatShading

```swift title="Declaration"
public var flatShading: Bool
```

The flatShading parameter.

##### fog

```swift title="Declaration"
public var fog: Bool
```

The fog parameter.

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a material with default values.

### init (2)

```swift title="Declaration"
public convenience init(parameters: Parameters)
```

Creates a material with the given parameters.

## Properties

### color

```swift title="Declaration"
public var color: Color = Color(0xffffff)
```

The base color of the material.

### matcap

```swift title="Declaration"
public var matcap: Texture? = nil
```

The matcap texture.

### map

```swift title="Declaration"
public var map: Texture? = nil
```

The color map texture.

### bumpMap

```swift title="Declaration"
public var bumpMap: Texture? = nil
```

The bump map texture.

### bumpScale

```swift title="Declaration"
public var bumpScale: Float = 1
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
public var displacementScale: Float = 1
```

How much the displacement map affects the mesh.

### displacementBias

```swift title="Declaration"
public var displacementBias: Float = 0
```

The offset of the displacement values.

### alphaMap

```swift title="Declaration"
public var alphaMap: Texture? = nil
```

The alpha map texture.

### wireframe

```swift title="Declaration"
public var wireframe: Bool = false
```

Whether the geometry is rendered as a wireframe.

### wireframeLinewidth

```swift title="Declaration"
public var wireframeLinewidth: Float = 1
```

The wireframe line thickness.

### flatShading

```swift title="Declaration"
public var flatShading: Bool = false
```

Whether flat shading is used.

### fog

```swift title="Declaration"
public var fog: Bool = true
```

Whether the material is affected by fog.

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

Defined in `Sources/ThreeMaterials/MeshMatcapMaterial.swift` and module `ThreeMaterials`.

