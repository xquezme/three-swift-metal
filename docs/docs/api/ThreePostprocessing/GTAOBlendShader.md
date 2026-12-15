---
title: "GTAOBlendShader"
sidebar_label: "GTAOBlendShader"
description: "The GTAOBlendShader shader definition for ShaderPass."
---

```swift title="Declaration"
public struct GTAOBlendShader: Sendable
```

The GTAOBlendShader shader definition for `ShaderPass`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "GTAOBlendShader",
    defines: [String: String]? = nil,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = GTAOBlendShader.defaultVertexShader,
    fragmentShader: String = GTAOBlendShader.defaultFragmentShader,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### defines

```swift title="Declaration"
public var defines: [String: String]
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
    varying vec2 vUv;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
    uniform float intensity;
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/GTAOShader.swift` and module `ThreePostprocessing`.

