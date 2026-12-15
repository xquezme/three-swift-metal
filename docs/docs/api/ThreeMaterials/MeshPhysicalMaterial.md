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
public var defines: [String: String] = ["STANDARD": "", "PHYSICAL": ""]
```

The defines parameter.

##### color

```swift title="Declaration"
public var color: Color = Color(0xffffff)
```

##### roughness

```swift title="Declaration"
public var roughness: CGFloat = 1
```

The roughness parameter.

##### metalness

```swift title="Declaration"
public var metalness: CGFloat = 0
```

The metalness parameter.

##### map

```swift title="Declaration"
public var map: Texture? = nil
```

The map parameter.

##### lightMap

```swift title="Declaration"
public var lightMap: Texture? = nil
```

The lightMap parameter.

##### lightMapIntensity

```swift title="Declaration"
public var lightMapIntensity: CGFloat = 1
```

The lightMapIntensity parameter.

##### aoMap

```swift title="Declaration"
public var aoMap: Texture? = nil
```

The aoMap parameter.

##### aoMapIntensity

```swift title="Declaration"
public var aoMapIntensity: CGFloat = 1
```

The aoMapIntensity parameter.

##### emissive

```swift title="Declaration"
public var emissive: Color = Color(0x000000)
```

##### emissiveIntensity

```swift title="Declaration"
public var emissiveIntensity: CGFloat = 1
```

The emissiveIntensity parameter.

##### emissiveMap

```swift title="Declaration"
public var emissiveMap: Texture? = nil
```

The emissiveMap parameter.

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

##### roughnessMap

```swift title="Declaration"
public var roughnessMap: Texture? = nil
```

The roughnessMap parameter.

##### metalnessMap

```swift title="Declaration"
public var metalnessMap: Texture? = nil
```

The metalnessMap parameter.

##### alphaMap

```swift title="Declaration"
public var alphaMap: Texture? = nil
```

The alphaMap parameter.

##### envMap

```swift title="Declaration"
public var envMap: Texture? = nil
```

The envMap parameter.

##### envMapRotation

```swift title="Declaration"
public var envMapRotation: Euler = Euler()
```

The envMapRotation parameter.

##### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: CGFloat = 1
```

The envMapIntensity parameter.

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

##### wireframeLinecap

```swift title="Declaration"
public var wireframeLinecap: String = "round"
/// The wireframeLinejoin parameter.
```

The wireframeLinecap parameter.

##### wireframeLinejoin

```swift title="Declaration"
public var wireframeLinejoin: String = "round"
/// The flatShading parameter.
```

##### flatShading

```swift title="Declaration"
public var flatShading: Bool = false
```

##### fog

```swift title="Declaration"
public var fog: Bool = true
```

The fog parameter.

##### anisotropy

```swift title="Declaration"
public var anisotropy: CGFloat = 0
```

The anisotropy parameter.

##### anisotropyRotation

```swift title="Declaration"
public var anisotropyRotation: CGFloat = 0
```

The anisotropyRotation parameter.

##### anisotropyMap

```swift title="Declaration"
public var anisotropyMap: Texture? = nil
```

The anisotropyMap parameter.

##### clearcoat

```swift title="Declaration"
public var clearcoat: CGFloat = 0
```

The clearcoat parameter.

##### clearcoatMap

```swift title="Declaration"
public var clearcoatMap: Texture? = nil
```

The clearcoatMap parameter.

##### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: CGFloat = 0
```

The clearcoatRoughness parameter.

##### clearcoatRoughnessMap

```swift title="Declaration"
public var clearcoatRoughnessMap: Texture? = nil
```

The clearcoatRoughnessMap parameter.

##### clearcoatNormalScale

```swift title="Declaration"
public var clearcoatNormalScale: Vector2 = Vector2(1, 1)
```

The clearcoatNormalScale parameter.

##### clearcoatNormalMap

```swift title="Declaration"
public var clearcoatNormalMap: Texture? = nil
```

The clearcoatNormalMap parameter.

##### diffuseRoughness

```swift title="Declaration"
public var diffuseRoughness: CGFloat = 0
```

The diffuseRoughness parameter.

##### diffuseRoughnessMap

```swift title="Declaration"
public var diffuseRoughnessMap: Texture? = nil
```

The diffuseRoughnessMap parameter.

##### dispersion

```swift title="Declaration"
public var dispersion: CGFloat = 0
```

The dispersion parameter.

##### ior

```swift title="Declaration"
public var ior: CGFloat = 1.5
```

The ior parameter.

##### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat? = nil
```

The reflectivity parameter.

##### iridescence

```swift title="Declaration"
public var iridescence: CGFloat = 0
```

The iridescence parameter.

##### iridescenceMap

```swift title="Declaration"
public var iridescenceMap: Texture? = nil
```

The iridescenceMap parameter.

##### iridescenceIOR

```swift title="Declaration"
public var iridescenceIOR: CGFloat = 1.3
```

The iridescenceIOR parameter.

##### iridescenceThicknessMinimum

```swift title="Declaration"
public var iridescenceThicknessMinimum: CGFloat = 100
```

The iridescenceThicknessMinimum parameter.

##### iridescenceThicknessMaximum

```swift title="Declaration"
public var iridescenceThicknessMaximum: CGFloat = 400
```

The iridescenceThicknessMaximum parameter.

##### iridescenceThicknessMap

```swift title="Declaration"
public var iridescenceThicknessMap: Texture? = nil
```

The iridescenceThicknessMap parameter.

##### iridescenceThicknessRange

```swift title="Declaration"
public var iridescenceThicknessRange: [CGFloat]? = nil
```

The iridescenceThicknessRange parameter.

##### retroreflectivity

```swift title="Declaration"
public var retroreflectivity: CGFloat = 0
```

The retroreflectivity parameter.

##### sheen

```swift title="Declaration"
public var sheen: CGFloat = 0
```

The sheen parameter.

##### sheenColor

```swift title="Declaration"
public var sheenColor: Color = Color(0x000000)
```

##### sheenColorMap

```swift title="Declaration"
public var sheenColorMap: Texture? = nil
```

The sheenColorMap parameter.

##### sheenRoughness

```swift title="Declaration"
public var sheenRoughness: CGFloat = 1
```

The sheenRoughness parameter.

##### sheenRoughnessMap

```swift title="Declaration"
public var sheenRoughnessMap: Texture? = nil
```

The sheenRoughnessMap parameter.

##### transmission

```swift title="Declaration"
public var transmission: CGFloat = 0
```

The transmission parameter.

##### transmissionMap

```swift title="Declaration"
public var transmissionMap: Texture? = nil
```

The transmissionMap parameter.

##### thickness

```swift title="Declaration"
public var thickness: CGFloat = 0
```

The thickness parameter.

##### thicknessMap

```swift title="Declaration"
public var thicknessMap: Texture? = nil
```

The thicknessMap parameter.

##### attenuationDistance

```swift title="Declaration"
public var attenuationDistance: CGFloat = .infinity
```

The attenuationDistance parameter.

##### attenuationColor

```swift title="Declaration"
public var attenuationColor: Color = Color(1, 1, 1)
```

##### specularIntensity

```swift title="Declaration"
public var specularIntensity: CGFloat = 1
```

The specularIntensity parameter.

##### specularIntensityMap

```swift title="Declaration"
public var specularIntensityMap: Texture? = nil
```

The specularIntensityMap parameter.

##### specularColor

```swift title="Declaration"
public var specularColor: Color = Color(1, 1, 1)
```

##### specularColorMap

```swift title="Declaration"
public var specularColorMap: Texture? = nil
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
public var anisotropy: CGFloat
```

The anisotropy strength.

### anisotropyRotation

```swift title="Declaration"
public var anisotropyRotation: CGFloat = 0
```

The anisotropy rotation in radians.

### anisotropyMap

```swift title="Declaration"
public var anisotropyMap: Texture? = nil
```

The anisotropy map texture.

### clearcoat

```swift title="Declaration"
public var clearcoat: CGFloat
```

The clearcoat layer strength.

### clearcoatMap

```swift title="Declaration"
public var clearcoatMap: Texture? = nil
```

The clearcoat map texture.

### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: CGFloat = 0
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
public var diffuseRoughness: CGFloat
```

The diffuse roughness of the material.

### diffuseRoughnessMap

```swift title="Declaration"
public var diffuseRoughnessMap: Texture? = nil
```

The diffuse roughness map texture.

### dispersion

```swift title="Declaration"
public var dispersion: CGFloat
```

The dispersion strength.

### ior

```swift title="Declaration"
public var ior: CGFloat = 1.5
```

The index of refraction.

### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat
```

How strongly the environment map affects the surface.

### iridescence

```swift title="Declaration"
public var iridescence: CGFloat
```

The iridescence strength.

### iridescenceMap

```swift title="Declaration"
public var iridescenceMap: Texture? = nil
```

The iridescence map texture.

### iridescenceIOR

```swift title="Declaration"
public var iridescenceIOR: CGFloat = 1.3
```

The index of refraction of the iridescent layer.

### iridescenceThicknessMinimum

```swift title="Declaration"
public var iridescenceThicknessMinimum: CGFloat = 100
```

The minimum thickness of the iridescent layer.

### iridescenceThicknessMaximum

```swift title="Declaration"
public var iridescenceThicknessMaximum: CGFloat = 400
```

The maximum thickness of the iridescent layer.

### iridescenceThicknessMap

```swift title="Declaration"
public var iridescenceThicknessMap: Texture? = nil
```

The iridescence thickness map texture.

### iridescenceThicknessRange

```swift title="Declaration"
public var iridescenceThicknessRange: [CGFloat]
```

The deprecated iridescence thickness range.

### retroreflectivity

```swift title="Declaration"
public var retroreflectivity: CGFloat
```

The retroreflectivity strength.

### sheen

```swift title="Declaration"
public var sheen: CGFloat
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
public var sheenRoughness: CGFloat = 1
```

The roughness of the sheen layer.

### sheenRoughnessMap

```swift title="Declaration"
public var sheenRoughnessMap: Texture? = nil
```

The sheen roughness map texture.

### transmission

```swift title="Declaration"
public var transmission: CGFloat
```

The transmission strength.

### transmissionMap

```swift title="Declaration"
public var transmissionMap: Texture? = nil
```

The transmission map texture.

### thickness

```swift title="Declaration"
public var thickness: CGFloat = 0
```

The thickness of transmissive surfaces.

### thicknessMap

```swift title="Declaration"
public var thicknessMap: Texture? = nil
```

The thickness map texture.

### attenuationDistance

```swift title="Declaration"
public var attenuationDistance: CGFloat = .infinity
```

The distance over which transmitted light attenuates.

### attenuationColor

```swift title="Declaration"
public var attenuationColor: Color = Color(1, 1, 1)
```

The color of transmitted light at maximum attenuation.

### specularIntensity

```swift title="Declaration"
public var specularIntensity: CGFloat = 1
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

Defined in `Sources/ThreeMaterials/Physical/MeshPhysicalMaterial.swift` and module `ThreeMaterials`.

