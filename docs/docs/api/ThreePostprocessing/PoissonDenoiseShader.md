---
title: "PoissonDenoiseShader"
sidebar_label: "PoissonDenoiseShader"
description: "Poisson denoise shader definition."
---

```swift title="Declaration"
public struct PoissonDenoiseShader: Sendable
```

Poisson denoise shader definition.

```js
const pass = new ShaderPass( PoissonDenoiseShader );
```

```swift
let pass = ShaderPass(shader: PoissonDenoiseShader().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "PoissonDenoiseShader",
    defines: [String: String]? = nil,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = PoissonDenoiseShader.defaultVertexShader,
    fragmentShader: String = PoissonDenoiseShader.defaultFragmentShader,
)
```

Creates a Poisson denoise shader definition.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The shader name.

### defines

```swift title="Declaration"
public var defines: [String: String]
```

The shader defines.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The shader uniforms.

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertex shader source.

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragment shader source.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying vec2 vUv;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    varying vec2 vUv;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/PoissonDenoiseShader.swift` and module `ThreePostprocessing`.

