---
title: "SepiaShader"
sidebar_label: "SepiaShader"
description: "Applies a sepia color grade with a configurable amount."
---

```swift title="Declaration"
public struct SepiaShader: Sendable
```

Applies a sepia color grade with a configurable amount.

```js
const pass = new ShaderPass( SepiaShader );
```

```swift
let pass = ShaderPass(shader: .sepia)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SepiaShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SepiaShader.defaultVertexShader,
    fragmentShader: String = SepiaShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse` and `amount`.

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
    uniform float amount;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SepiaShader.swift` and module `ThreePostprocessing`.

