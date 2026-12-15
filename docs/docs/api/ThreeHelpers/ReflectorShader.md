---
title: "ReflectorShader"
sidebar_label: "ReflectorShader"
description: "The default reflection projection shader for Reflector."
---

```swift title="Declaration"
public struct ReflectorShader: Sendable
```

The default reflection projection shader for `Reflector`.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ReflectorShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ReflectorShader.defaultVertexShader,
    fragmentShader: String = ReflectorShader.defaultFragmentShader,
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

Defined in `Sources/ThreeHelpers/Effects/Reflector.swift` and module `ThreeHelpers`.

