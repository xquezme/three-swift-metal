---
title: "SMAAEdgesShader"
sidebar_label: "SMAAEdgesShader"
description: "The SMAAEdgesShader shader definition for ShaderPass."
---

```swift title="Declaration"
public struct SMAAEdgesShader: Sendable
```

The SMAAEdgesShader shader definition for `ShaderPass`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SMAAEdgesShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SMAAEdgesShader.defaultVertexShader,
    fragmentShader: String = SMAAEdgesShader.defaultFragmentShader,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = #"""
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

Defined in `Sources/ThreePostprocessing/Shaders/SMAAStructShaders.swift` and module `ThreePostprocessing`.

