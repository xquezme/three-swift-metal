---
title: "ToonShader2"
sidebar_label: "ToonShader2"
description: "Stylized two-tone outline shader."
---

```swift title="Declaration"
public struct ToonShader2: Sendable
```

Stylized two-tone outline shader.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ToonShader2",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ToonShader2.defaultVertexShader,
    fragmentShader: String = ToonShader2.defaultFragmentShader,
)
```

Creates the Toon2 shader definition.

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

