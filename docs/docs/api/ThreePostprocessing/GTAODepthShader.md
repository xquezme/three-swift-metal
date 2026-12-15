---
title: "GTAODepthShader"
sidebar_label: "GTAODepthShader"
description: "The GTAODepthShader shader definition for ShaderPass."
---

```swift title="Declaration"
public struct GTAODepthShader: Sendable
```

The GTAODepthShader shader definition for `ShaderPass`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "GTAODepthShader",
    defines: [String: String]? = nil,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = GTAODepthShader.defaultVertexShader,
    fragmentShader: String = GTAODepthShader.defaultFragmentShader,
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

Defined in `Sources/ThreePostprocessing/Shaders/GTAOShader.swift` and module `ThreePostprocessing`.

