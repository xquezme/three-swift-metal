---
title: "TriangleBlurShader"
sidebar_label: "TriangleBlurShader"
description: "Applies a triangular blur kernel."
---

```swift title="Declaration"
public struct TriangleBlurShader: Sendable
```

Applies a triangular blur kernel.

```js
const pass = new ShaderPass( TriangleBlurShader );
```

```swift
let pass = ShaderPass(shader: .triangleBlur)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "TriangleBlurShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = TriangleBlurShader.defaultVertexShader,
    fragmentShader: String = TriangleBlurShader.defaultFragmentShader,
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
    #include <common>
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

Defined in `Sources/ThreePostprocessing/Shaders/TriangleBlurShader.swift` and module `ThreePostprocessing`.

