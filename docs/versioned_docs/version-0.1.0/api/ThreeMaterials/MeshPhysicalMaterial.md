---
title: "MeshPhysicalMaterial"
sidebar_label: "MeshPhysicalMaterial"
description: "A physically based material that extends the standard material with clearcoat, transmission, sheen, and other effects."
---

```swift title="Declaration"
open class MeshPhysicalMaterial: MeshStandardMaterial
```

A physically based material that extends the standard material with clearcoat, transmission, sheen, and other effects.

```js
const material = new THREE.MeshPhysicalMaterial( { clearcoat: 1.0, ior: 1.4 } );
```

```swift
let material = MeshPhysicalMaterial(parameters: .init(clearcoat: 1.0, ior: 1.4))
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

##### roughness

```swift title="Declaration"
public var roughness: Float
```

The roughness parameter.

##### metalness

```swift title="Declaration"
public var metalness: Float
```

The metalness parameter.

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

##### roughnessMap

```swift title="Declaration"
public var roughnessMap: Texture?
```

The roughnessMap parameter.

##### metalnessMap

```swift title="Declaration"
public var metalnessMap: Texture?
```

The metalnessMap parameter.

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

##### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: Float
```

The envMapIntensity parameter.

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

##### anisotropy

```swift title="Declaration"
public var anisotropy: Float
```

The anisotropy parameter.

##### anisotropyRotation

```swift title="Declaration"
public var anisotropyRotation: Float
```

The anisotropyRotation parameter.

##### anisotropyMap

```swift title="Declaration"
public var anisotropyMap: Texture?
```

The anisotropyMap parameter.

##### clearcoat

```swift title="Declaration"
public var clearcoat: Float
```

The clearcoat parameter.

##### clearcoatMap

```swift title="Declaration"
public var clearcoatMap: Texture?
```

The clearcoatMap parameter.

##### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: Float
```

The clearcoatRoughness parameter.

##### clearcoatRoughnessMap

```swift title="Declaration"
public var clearcoatRoughnessMap: Texture?
```

The clearcoatRoughnessMap parameter.

##### clearcoatNormalScale

```swift title="Declaration"
public var clearcoatNormalScale: Vector2
```

The clearcoatNormalScale parameter.

##### clearcoatNormalMap

```swift title="Declaration"
public var clearcoatNormalMap: Texture?
```

The clearcoatNormalMap parameter.

##### diffuseRoughness

```swift title="Declaration"
public var diffuseRoughness: Float
```

The diffuseRoughness parameter.

##### diffuseRoughnessMap

```swift title="Declaration"
public var diffuseRoughnessMap: Texture?
```

The diffuseRoughnessMap parameter.

##### dispersion

```swift title="Declaration"
public var dispersion: Float
```

The dispersion parameter.

##### ior

```swift title="Declaration"
public var ior: Float
```

The ior parameter.

##### reflectivity

```swift title="Declaration"
public var reflectivity: Float?
```

The reflectivity parameter.

##### iridescence

```swift title="Declaration"
public var iridescence: Float
```

The iridescence parameter.

##### iridescenceMap

```swift title="Declaration"
public var iridescenceMap: Texture?
```

The iridescenceMap parameter.

##### iridescenceIOR

```swift title="Declaration"
public var iridescenceIOR: Float
```

The iridescenceIOR parameter.

##### iridescenceThicknessMinimum

```swift title="Declaration"
public var iridescenceThicknessMinimum: Float
```

The iridescenceThicknessMinimum parameter.

##### iridescenceThicknessMaximum

```swift title="Declaration"
public var iridescenceThicknessMaximum: Float
```

The iridescenceThicknessMaximum parameter.

##### iridescenceThicknessMap

```swift title="Declaration"
public var iridescenceThicknessMap: Texture?
```

The iridescenceThicknessMap parameter.

##### iridescenceThicknessRange

```swift title="Declaration"
public var iridescenceThicknessRange: [Float]?
```

The iridescenceThicknessRange parameter.

##### retroreflectivity

```swift title="Declaration"
public var retroreflectivity: Float
```

The retroreflectivity parameter.

##### sheen

```swift title="Declaration"
public var sheen: Float
```

The sheen parameter.

##### sheenColor

```swift title="Declaration"
public var sheenColor: Color
```

The sheenColor parameter.

##### sheenColorMap

```swift title="Declaration"
public var sheenColorMap: Texture?
```

The sheenColorMap parameter.

##### sheenRoughness

```swift title="Declaration"
public var sheenRoughness: Float
```

The sheenRoughness parameter.

##### sheenRoughnessMap

```swift title="Declaration"
public var sheenRoughnessMap: Texture?
```

The sheenRoughnessMap parameter.

##### transmission

```swift title="Declaration"
public var transmission: Float
```

The transmission parameter.

##### transmissionMap

```swift title="Declaration"
public var transmissionMap: Texture?
```

The transmissionMap parameter.

##### thickness

```swift title="Declaration"
public var thickness: Float
```

The thickness parameter.

##### thicknessMap

```swift title="Declaration"
public var thicknessMap: Texture?
```

The thicknessMap parameter.

##### attenuationDistance

```swift title="Declaration"
public var attenuationDistance: Float
```

The attenuationDistance parameter.

##### attenuationColor

```swift title="Declaration"
public var attenuationColor: Color
```

The attenuationColor parameter.

##### specularIntensity

```swift title="Declaration"
public var specularIntensity: Float
```

The specularIntensity parameter.

##### specularIntensityMap

```swift title="Declaration"
public var specularIntensityMap: Texture?
```

The specularIntensityMap parameter.

##### specularColor

```swift title="Declaration"
public var specularColor: Color
```

The specularColor parameter.

##### specularColorMap

```swift title="Declaration"
public var specularColorMap: Texture?
```

The specularColorMap parameter.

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

### anisotropy

```swift title="Declaration"
public var anisotropy: Float
```

The anisotropy strength.

### anisotropyRotation

```swift title="Declaration"
public var anisotropyRotation: Float = 0
```

The anisotropy rotation in radians.

### anisotropyMap

```swift title="Declaration"
public var anisotropyMap: Texture? = nil
```

The anisotropy map texture.

### clearcoat

```swift title="Declaration"
public var clearcoat: Float
```

The clearcoat layer strength.

### clearcoatMap

```swift title="Declaration"
public var clearcoatMap: Texture? = nil
```

The clearcoat map texture.

### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: Float = 0
```

The roughness of the clearcoat layer.

### clearcoatRoughnessMap

```swift title="Declaration"
public var clearcoatRoughnessMap: Texture? = nil
```

The clearcoat roughness map texture.

### clearcoatNormalScale

```swift title="Declaration"
public var clearcoatNormalScale: Vector2 = Vector2(1, 1)
```

How much the clearcoat normal map affects the surface.

### clearcoatNormalMap

```swift title="Declaration"
public var clearcoatNormalMap: Texture? = nil
```

The clearcoat normal map texture.

### diffuseRoughness

```swift title="Declaration"
public var diffuseRoughness: Float
```

The diffuse roughness of the material.

### diffuseRoughnessMap

```swift title="Declaration"
public var diffuseRoughnessMap: Texture? = nil
```

The diffuse roughness map texture.

### dispersion

```swift title="Declaration"
public var dispersion: Float
```

The dispersion strength.

### ior

```swift title="Declaration"
public var ior: Float = 1.5
```

The index of refraction.

### reflectivity

```swift title="Declaration"
public var reflectivity: Float
```

How strongly the environment map affects the surface.

### iridescence

```swift title="Declaration"
public var iridescence: Float
```

The iridescence strength.

### iridescenceMap

```swift title="Declaration"
public var iridescenceMap: Texture? = nil
```

The iridescence map texture.

### iridescenceIOR

```swift title="Declaration"
public var iridescenceIOR: Float = 1.3
```

The index of refraction of the iridescent layer.

### iridescenceThicknessMinimum

```swift title="Declaration"
public var iridescenceThicknessMinimum: Float = 100
```

The minimum thickness of the iridescent layer.

### iridescenceThicknessMaximum

```swift title="Declaration"
public var iridescenceThicknessMaximum: Float = 400
```

The maximum thickness of the iridescent layer.

### iridescenceThicknessMap

```swift title="Declaration"
public var iridescenceThicknessMap: Texture? = nil
```

The iridescence thickness map texture.

### iridescenceThicknessRange

```swift title="Declaration"
public var iridescenceThicknessRange: [Float]
```

The deprecated iridescence thickness range.

### retroreflectivity

```swift title="Declaration"
public var retroreflectivity: Float
```

The retroreflectivity strength.

### sheen

```swift title="Declaration"
public var sheen: Float
```

The sheen strength.

### sheenColor

```swift title="Declaration"
public var sheenColor: Color = Color(0x000000)
```

The sheen color.

### sheenColorMap

```swift title="Declaration"
public var sheenColorMap: Texture? = nil
```

The sheen color map texture.

### sheenRoughness

```swift title="Declaration"
public var sheenRoughness: Float = 1
```

The roughness of the sheen layer.

### sheenRoughnessMap

```swift title="Declaration"
public var sheenRoughnessMap: Texture? = nil
```

The sheen roughness map texture.

### transmission

```swift title="Declaration"
public var transmission: Float
```

The transmission strength.

### transmissionMap

```swift title="Declaration"
public var transmissionMap: Texture? = nil
```

The transmission map texture.

### thickness

```swift title="Declaration"
public var thickness: Float = 0
```

The thickness of transmissive surfaces.

### thicknessMap

```swift title="Declaration"
public var thicknessMap: Texture? = nil
```

The thickness map texture.

### attenuationDistance

```swift title="Declaration"
public var attenuationDistance: Float = .infinity
```

The distance over which transmitted light attenuates.

### attenuationColor

```swift title="Declaration"
public var attenuationColor: Color = Color(1, 1, 1)
```

The color of transmitted light at maximum attenuation.

### specularIntensity

```swift title="Declaration"
public var specularIntensity: Float = 1
```

The intensity of the specular reflection.

### specularIntensityMap

```swift title="Declaration"
public var specularIntensityMap: Texture? = nil
```

The specular intensity map texture.

### specularColor

```swift title="Declaration"
public var specularColor: Color = Color(1, 1, 1)
```

The color of the specular reflection.

### specularColorMap

```swift title="Declaration"
public var specularColorMap: Texture? = nil
```

The specular color map texture.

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

Defined in `Sources/ThreeMaterials/MeshPhysicalMaterial.swift` and module `ThreeMaterials`.

