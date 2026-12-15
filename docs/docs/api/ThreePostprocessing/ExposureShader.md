---
title: "ExposureShader"
sidebar_label: "ExposureShader"
description: "Scales the sampled color by an exposure factor."
---

```swift title="Declaration"
public struct ExposureShader: Sendable
```

Scales the sampled color by an exposure factor.

```js
const pass = new ShaderPass( ExposureShader );
```

```swift
let pass = ShaderPass(shader: .exposure)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ExposureShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ExposureShader.defaultVertexShader,
    fragmentShader: String = ExposureShader.defaultFragmentShader,
)
```

Creates the shader definition.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The shader name.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The shader uniforms: `tDiffuse` and `exposure`.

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
    uniform float exposure;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ExposureShader.swift` and module `ThreePostprocessing`.

