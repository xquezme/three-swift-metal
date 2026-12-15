---
title: "NormalMapShader"
sidebar_label: "NormalMapShader"
description: "Converts a height map into a tangent-space normal map."
---

```swift title="Declaration"
public struct NormalMapShader: Sendable
```

Converts a height map into a tangent-space normal map.

```js
const pass = new ShaderPass( NormalMapShader );
```

```swift
let pass = ShaderPass(shader: .normalMap)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "NormalMapShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = NormalMapShader.defaultVertexShader,
    fragmentShader: String = NormalMapShader.defaultFragmentShader,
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
    uniform float height;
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

Defined in `Sources/ThreePostprocessing/Shaders/NormalMapShader.swift` and module `ThreePostprocessing`.

