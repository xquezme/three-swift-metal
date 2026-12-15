---
title: "MeshPhongMaterial"
sidebar_label: "MeshPhongMaterial"
description: "A material for shiny surfaces with specular highlights."
---

```swift title="Declaration"
open class MeshPhongMaterial: Material
```

A material for shiny surfaces with specular highlights.

```js
const material = new THREE.MeshPhongMaterial( { shininess: 100 } );
```

```swift
let material = MeshPhongMaterial(parameters: .init(shininess: 100))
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

##### specular

```swift title="Declaration"
public var specular: Color
```

The specular parameter.

##### shininess

```swift title="Declaration"
public var shininess: Float
```

The shininess parameter.

##### map

```swift title="Declaration"
public var map: Texture?
```

The map parameter.

##### lightMap

```swift title="Declaration"
public var lightMap: Texture?
```

The lightMap parameter.

##### lightMapIntensity

```swift title="Declaration"
public var lightMapIntensity: Float
```

The lightMapIntensity parameter.

##### aoMap

```swift title="Declaration"
public var aoMap: Texture?
```

The aoMap parameter.

##### aoMapIntensity

```swift title="Declaration"
public var aoMapIntensity: Float
```

The aoMapIntensity parameter.

##### emissive

```swift title="Declaration"
public var emissive: Color
```

The emissive parameter.

##### emissiveIntensity

```swift title="Declaration"
public var emissiveIntensity: Float
```

The emissiveIntensity parameter.

##### emissiveMap

```swift title="Declaration"
public var emissiveMap: Texture?
```

The emissiveMap parameter.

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

##### specularMap

```swift title="Declaration"
public var specularMap: Texture?
```

The specularMap parameter.

##### alphaMap

```swift title="Declaration"
public var alphaMap: Texture?
```

The alphaMap parameter.

##### envMap

```swift title="Declaration"
public var envMap: Texture?
```

The envMap parameter.

##### envMapRotation

```swift title="Declaration"
public var envMapRotation: Euler
```

The envMapRotation parameter.

##### combine

```swift title="Declaration"
public var combine: CombineOperation
```

The combine parameter.

##### reflectivity

```swift title="Declaration"
public var reflectivity: Float
```

The reflectivity parameter.

##### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: Float
```

The envMapIntensity parameter.

##### refractionRatio

```swift title="Declaration"
public var refractionRatio: Float
```

The refractionRatio parameter.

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

##### wireframeLinecap

```swift title="Declaration"
public var wireframeLinecap: String
```

The wireframeLinecap parameter.

##### wireframeLinejoin

```swift title="Declaration"
public var wireframeLinejoin: String
```

The wireframeLinejoin parameter.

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

### specular

```swift title="Declaration"
public var specular: Color = Color(0x111111)
```

The specular color of the material.

### shininess

```swift title="Declaration"
public var shininess: Float = 30
```

The shininess of the specular highlight.

### map

```swift title="Declaration"
public var map: Texture? = nil
```

The color map texture.

### lightMap

```swift title="Declaration"
public var lightMap: Texture? = nil
```

The baked light map texture.

### lightMapIntensity

```swift title="Declaration"
public var lightMapIntensity: Float = 1
```

The intensity of the baked light.

### aoMap

```swift title="Declaration"
public var aoMap: Texture? = nil
```

The ambient occlusion map texture.

### aoMapIntensity

```swift title="Declaration"
public var aoMapIntensity: Float = 1
```

The intensity of the ambient occlusion effect.

### emissive

```swift title="Declaration"
public var emissive: Color = Color(0x000000)
```

The emissive color of the material.

### emissiveIntensity

```swift title="Declaration"
public var emissiveIntensity: Float = 1
```

The intensity of the emissive color.

### emissiveMap

```swift title="Declaration"
public var emissiveMap: Texture? = nil
```

The emissive map texture.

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

### specularMap

```swift title="Declaration"
public var specularMap: Texture? = nil
```

The specular map texture.

### alphaMap

```swift title="Declaration"
public var alphaMap: Texture? = nil
```

The alpha map texture.

### envMap

```swift title="Declaration"
public var envMap: Texture? = nil
```

The environment map texture.

### envMapRotation

```swift title="Declaration"
public var envMapRotation: Euler = Euler()
```

The rotation of the environment map.

### combine

```swift title="Declaration"
public var combine: CombineOperation = MultiplyOperation
```

How the environment map is combined with the surface color.

### reflectivity

```swift title="Declaration"
public var reflectivity: Float = 1
```

How strongly the environment map affects the surface.

### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: Float = 1
```

The intensity of the environment map.

### refractionRatio

```swift title="Declaration"
public var refractionRatio: Float = 0.98
```

The refraction ratio used for refraction mappings.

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

### wireframeLinecap

```swift title="Declaration"
public var wireframeLinecap: String = "round"
```

The appearance of wireframe ends.

### wireframeLinejoin

```swift title="Declaration"
public var wireframeLinejoin: String = "round"
```

The appearance of wireframe joints.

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

Defined in `Sources/ThreeMaterials/MeshPhongMaterial.swift` and module `ThreeMaterials`.

