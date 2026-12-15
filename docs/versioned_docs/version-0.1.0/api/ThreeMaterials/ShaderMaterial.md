---
title: "ShaderMaterial"
sidebar_label: "ShaderMaterial"
description: "A material for custom GLSL shaders with built-in engine integration."
---

```swift title="Declaration"
open class ShaderMaterial: Material
```

A material for custom GLSL shaders with built-in engine integration.

```js
const material = new THREE.ShaderMaterial();
```

```swift
let material = ShaderMaterial()
```

## Nested Types

### Extensions

```swift title="Declaration"
public struct Extensions: Sendable, Equatable
```

Optional WebGL 2 extensions enabled for the material.

```js
material.extensions.clipCullDistance = true;
```

```swift
material.extensions.clipCullDistance = true
```

#### Initializers

##### init

```swift title="Declaration"
public init(clipCullDistance: Bool = false, multiDraw: Bool = false)
```

Creates an extensions configuration.

#### Properties

##### clipCullDistance

```swift title="Declaration"
public var clipCullDistance: Bool
```

Enables vertex shader clipping.

##### multiDraw

```swift title="Declaration"
public var multiDraw: Bool
```

Enables vertex shader multi-draw.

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
    forceSinglePass: Bool = true,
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

##### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The uniforms parameter.

##### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup]
```

The uniformsGroups parameter.

##### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertexShader parameter.

##### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragmentShader parameter.

##### linewidth

```swift title="Declaration"
public var linewidth: Float
```

The linewidth parameter.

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

##### fog

```swift title="Declaration"
public var fog: Bool
```

The fog parameter.

##### lights

```swift title="Declaration"
public var lights: Bool
```

The lights parameter.

##### clipping

```swift title="Declaration"
public var clipping: Bool
```

The clipping parameter.

##### extensions

```swift title="Declaration"
public var extensions: Extensions
```

The extensions parameter.

##### defaultAttributeValues

```swift title="Declaration"
public var defaultAttributeValues: [String: [Float]]
```

The defaultAttributeValues parameter.

##### index0AttributeName

```swift title="Declaration"
public var index0AttributeName: String?
```

The index0AttributeName parameter.

##### uniformsNeedUpdate

```swift title="Declaration"
public var uniformsNeedUpdate: Bool
```

The uniformsNeedUpdate parameter.

##### glslVersion

```swift title="Declaration"
public var glslVersion: GLSLVersion?
```

The glslVersion parameter.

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

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform] = [:]
```

The shader uniforms.

### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup] = []
```

The uniform groups processed by the shader.

### vertexShader

```swift title="Declaration"
public var vertexShader: String = DefaultShaderSources.vertex
```

The vertex shader source.

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String = DefaultShaderSources.fragment
```

The fragment shader source.

### linewidth

```swift title="Declaration"
public var linewidth: Float = 1
```

The line thickness.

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

### fog

```swift title="Declaration"
public var fog: Bool = false
```

Whether the material is affected by fog.

### lights

```swift title="Declaration"
public var lights: Bool = false
```

Whether the shader uses built-in lighting uniforms.

### clipping

```swift title="Declaration"
public var clipping: Bool = false
```

Whether the shader uses clipping planes.

### extensions

```swift title="Declaration"
public var extensions: Extensions = Extensions()
```

The shader extensions enabled for the material.

### defaultAttributeValues

```swift title="Declaration"
public var defaultAttributeValues: [String: [Float]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
```

Default attribute values used when a geometry lacks an attribute.

### index0AttributeName

```swift title="Declaration"
public var index0AttributeName: String? = nil
```

The generic attribute location bound to index zero.

### uniformsNeedUpdate

```swift title="Declaration"
public var uniformsNeedUpdate: Bool = false
```

Whether uniforms are updated before the next render.

### glslVersion

```swift title="Declaration"
public var glslVersion: GLSLVersion? = nil
```

The GLSL version of the shader source.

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

Defined in `Sources/ThreeMaterials/ShaderMaterial.swift` and module `ThreeMaterials`.

