---
title: "WaterRefractionShader"
sidebar_label: "WaterRefractionShader"
description: "Simulates water refraction with animated distortion and overlay blending."
---

```swift title="Declaration"
public struct WaterRefractionShader: Sendable
```

Simulates water refraction with animated distortion and overlay blending.

```js
const pass = new ShaderPass( WaterRefractionShader );
```

```swift
let pass = ShaderPass(shader: .waterRefraction)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "WaterRefractionShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = WaterRefractionShader.defaultVertexShader,
    fragmentShader: String = WaterRefractionShader.defaultFragmentShader,
    defines: [String: String] = [:],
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
    uniform mat4 textureMatrix;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

The default fragment shader source.

### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions passed to the shader material.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/WaterRefractionShader.swift` and module `ThreePostprocessing`.

