---
title: "ToonShaderDotted"
sidebar_label: "ToonShaderDotted"
description: "Dotted toon shader."
---

```swift title="Declaration"
public struct ToonShaderDotted: Sendable
```

Dotted toon shader.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ToonShaderDotted",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ToonShaderDotted.defaultVertexShader,
    fragmentShader: String = ToonShaderDotted.defaultFragmentShader,
)
```

Creates the dotted toon shader definition.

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
    varying vec3 vNormal;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 uBaseColor;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ToonShader.swift` and module `ThreePostprocessing`.

