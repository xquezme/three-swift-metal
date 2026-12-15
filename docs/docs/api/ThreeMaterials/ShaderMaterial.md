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
public var forceSinglePass: Bool = true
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

##### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform] = [:]
```

The uniforms parameter.

##### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup] = []
```

The uniformsGroups parameter.

##### vertexShader

```swift title="Declaration"
public var vertexShader: String =
    "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n"
```

The vertexShader parameter.

##### fragmentShader

```swift title="Declaration"
public var fragmentShader: String = "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n"
/// The linewidth parameter.
```

The fragmentShader parameter.

##### linewidth

```swift title="Declaration"
public var linewidth: CGFloat = 1
```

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

##### fog

```swift title="Declaration"
public var fog: Bool = false
```

The fog parameter.

##### lights

```swift title="Declaration"
public var lights: Bool = false
```

The lights parameter.

##### clipping

```swift title="Declaration"
public var clipping: Bool = false
```

The clipping parameter.

##### extensions

```swift title="Declaration"
public var extensions: Extensions = Extensions()
```

The extensions parameter.

##### defaultAttributeValues

```swift title="Declaration"
public var defaultAttributeValues: [String: [CGFloat]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
```

The defaultAttributeValues parameter.

##### index0AttributeName

```swift title="Declaration"
public var index0AttributeName: String? = nil
```

The index0AttributeName parameter.

##### uniformsNeedUpdate

```swift title="Declaration"
public var uniformsNeedUpdate: Bool = false
```

The uniformsNeedUpdate parameter.

##### glslVersion

```swift title="Declaration"
public var glslVersion: GLSLVersion? = nil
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
public var linewidth: CGFloat = 1
```

The line thickness.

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
public var defaultAttributeValues: [String: [CGFloat]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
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

Defined in `Sources/ThreeMaterials/Core/ShaderMaterial.swift` and module `ThreeMaterials`.

