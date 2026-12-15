---
title: "ACESFilmicToneMappingShader"
sidebar_label: "ACESFilmicToneMappingShader"
description: "Applies the ACES filmic tone mapping curve with exposure control."
---

```swift title="Declaration"
public struct ACESFilmicToneMappingShader: Sendable
```

Applies the ACES filmic tone mapping curve with exposure control.

```js
const pass = new ShaderPass( ACESFilmicToneMappingShader );
```

```swift
let pass = ShaderPass(shader: .acesFilmicToneMapping)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ACESFilmicToneMappingShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ACESFilmicToneMappingShader.defaultVertexShader,
    fragmentShader: String = ACESFilmicToneMappingShader.defaultFragmentShader,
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
    varying vec2 vUv;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    #define saturate(a) clamp(a, 0.0, 1.0)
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

Defined in `Sources/ThreePostprocessing/Shaders/ACESFilmicToneMappingShader.swift` and module `ThreePostprocessing`.

