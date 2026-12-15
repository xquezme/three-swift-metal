---
title: "SSRDepthShader"
sidebar_label: "SSRDepthShader"
description: "The SSRDepthShader shader definition for ShaderPass."
---

```swift title="Declaration"
public struct SSRDepthShader: Sendable
```

The SSRDepthShader shader definition for `ShaderPass`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SSRDepthShader",
    defines: [String: String]? = nil,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SSRDepthShader.defaultVertexShader,
    fragmentShader: String = SSRDepthShader.defaultFragmentShader,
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
    uniform sampler2D tDepth;
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SSRShader.swift` and module `ThreePostprocessing`.

