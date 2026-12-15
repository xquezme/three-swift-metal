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

##### color

```swift title="Declaration"
public var color: Color = Color(0xffffff)
```

##### specular

```swift title="Declaration"
public var specular: Color = Color(0x111111)
```

##### shininess

```swift title="Declaration"
public var shininess: CGFloat = 30
```

The shininess parameter.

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

##### specularMap

```swift title="Declaration"
public var specularMap: Texture? = nil
```

The specularMap parameter.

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

##### combine

```swift title="Declaration"
public var combine: CombineOperation = MultiplyOperation
```

The combine parameter.

##### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat = 1
```

The reflectivity parameter.

##### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: CGFloat = 1
```

The envMapIntensity parameter.

##### refractionRatio

```swift title="Declaration"
public var refractionRatio: CGFloat = 0.98
```

The refractionRatio parameter.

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

## Initializers

### init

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
public var shininess: CGFloat = 30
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
public var lightMapIntensity: CGFloat = 1
```

The intensity of the baked light.

### aoMap

```swift title="Declaration"
public var aoMap: Texture? = nil
```

The ambient occlusion map texture.

### aoMapIntensity

```swift title="Declaration"
public var aoMapIntensity: CGFloat = 1
```

The intensity of the ambient occlusion effect.

### emissive

```swift title="Declaration"
public var emissive: Color = Color(0x000000)
```

The emissive color of the material.

### emissiveIntensity

```swift title="Declaration"
public var emissiveIntensity: CGFloat = 1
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
public var reflectivity: CGFloat = 1
```

How strongly the environment map affects the surface.

### envMapIntensity

```swift title="Declaration"
public var envMapIntensity: CGFloat = 1
```

The intensity of the environment map.

### refractionRatio

```swift title="Declaration"
public var refractionRatio: CGFloat = 0.98
```

The refraction ratio used for refraction mappings.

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

Defined in `Sources/ThreeMaterials/Standard/MeshPhongMaterial.swift` and module `ThreeMaterials`.

