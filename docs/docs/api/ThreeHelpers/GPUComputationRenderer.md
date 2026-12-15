---
title: "GPUComputationRenderer"
sidebar_label: "GPUComputationRenderer"
description: "CPU-side controller for GPU ping-pong computation variables."
---

```swift title="Declaration"
public final class GPUComputationRenderer
```

CPU-side controller for GPU ping-pong computation variables.

```js
const gpu = new GPUComputationRenderer( 64, 64, renderer );
gpu.addVariable( 'pos', shader, gpu.createTexture() );
```

```swift
let gpu = GPUComputationRenderer(sizeX: 64, sizeY: 64, renderer: renderer)
let variable = gpu.addVariable("pos", shader, gpu.createTexture())
```

## Nested Types

### Variable

```swift title="Declaration"
public final class Variable
```

A computation variable with ping-pong render targets.

#### Initializers

##### init

```swift title="Declaration"
public init(name: String, computeFragmentShader: String, initialValueTexture: DataTexture?)
```

#### Properties

##### name

```swift title="Declaration"
public let name: String
```

##### computeFragmentShader

```swift title="Declaration"
public var computeFragmentShader: String
```

##### initialValueTexture

```swift title="Declaration"
public var initialValueTexture: DataTexture?
```

##### dependencies

```swift title="Declaration"
public var dependencies: [Variable] = []
```

##### renderTargets

```swift title="Declaration"
public var renderTargets: [MetalRenderTarget?] = [nil, nil]
```

##### material

```swift title="Declaration"
public var material: ShaderMaterial?
```

##### wrapS

```swift title="Declaration"
public var wrapS: TextureWrapping = ClampToEdgeWrapping
```

##### wrapT

```swift title="Declaration"
public var wrapT: TextureWrapping = ClampToEdgeWrapping
```

##### minFilter

```swift title="Declaration"
public var minFilter: TextureFilter = NearestFilter
```

##### magFilter

```swift title="Declaration"
public var magFilter: TextureFilter = NearestFilter
```

##### needsUpdate

```swift title="Declaration"
public var needsUpdate = true
```

## Initializers

### init

```swift title="Declaration"
public init(sizeX: Int, sizeY: Int, renderer: MetalRenderer)
```

## Properties

### sizeX

```swift title="Declaration"
public let sizeX: Int
```

### sizeY

```swift title="Declaration"
public let sizeY: Int
```

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### variables

```swift title="Declaration"
public var variables: [Variable] = []
```

### currentTextureIndex

```swift title="Declaration"
public var currentTextureIndex = 0
```

### dataType

```swift title="Declaration"
public var dataType: TextureDataType = FloatType
```

### error

```swift title="Declaration"
public var error: String?
```

## Methods

### setDataType

```swift title="Declaration"
public func setDataType(_ type: TextureDataType)
```

### addVariable

```swift title="Declaration"
public func addVariable(
    _ variableName: String,
    _ computeFragmentShader: String,
    _ initialValueTexture: DataTexture?,
) -> Variable
```

### setVariableDependencies

```swift title="Declaration"
public func setVariableDependencies(_ variable: Variable, _ dependencies: [Variable])
```

### initialize

```swift title="Declaration"
public func initialize() -> String?
```

### compute

```swift title="Declaration"
public func compute()
```

### getCurrentRenderTarget

```swift title="Declaration"
public func getCurrentRenderTarget(_ variable: Variable) -> MetalRenderTarget?
```

### getAlternateRenderTarget

```swift title="Declaration"
public func getAlternateRenderTarget(_ variable: Variable) -> MetalRenderTarget?
```

### createShaderMaterial

```swift title="Declaration"
public func createShaderMaterial(_ fragmentShader: String) -> ShaderMaterial
```

### createRenderTarget

```swift title="Declaration"
public func createRenderTarget(
    wrapS: TextureWrapping = ClampToEdgeWrapping,
    wrapT: TextureWrapping = ClampToEdgeWrapping,
    minFilter: TextureFilter = NearestFilter,
    magFilter: TextureFilter = NearestFilter,
) -> MetalRenderTarget?
```

### createTexture

```swift title="Declaration"
public func createTexture() -> DataTexture
```

### renderTexture

```swift title="Declaration"
public func renderTexture(_ input: Texture?, _ output: MetalRenderTarget?)
```

### doRenderTarget

```swift title="Declaration"
public func doRenderTarget(_ material: ShaderMaterial?, _ output: MetalRenderTarget)
```

### addResolutionDefine

```swift title="Declaration"
public func addResolutionDefine(_ shader: String) -> String
```

### dispose

```swift title="Declaration"
public func dispose()
```

Defined in `Sources/ThreeHelpers/Pipeline/GPUComputationRenderer.swift` and module `ThreeHelpers`.

