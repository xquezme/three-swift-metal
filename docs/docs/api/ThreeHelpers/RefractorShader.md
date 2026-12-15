---
title: "RefractorShader"
sidebar_label: "RefractorShader"
description: "The default refraction projection shader for Refractor."
---

```swift title="Declaration"
public struct RefractorShader: Sendable
```

The default refraction projection shader for `Refractor`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "RefractorShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = RefractorShader.defaultVertexShader,
    fragmentShader: String = RefractorShader.defaultFragmentShader,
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
public static let defaultVertexShader = """
    uniform mat4 textureMatrix;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

Defined in `Sources/ThreeHelpers/Effects/Refractor.swift` and module `ThreeHelpers`.

