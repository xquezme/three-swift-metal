---
title: "VelocityShader"
sidebar_label: "VelocityShader"
description: "Mesh velocity shader for motion vectors."
---

```swift title="Declaration"
public struct VelocityShader: Sendable
```

Mesh velocity shader for motion vectors.

```js
const material = new THREE.ShaderMaterial( VelocityShader );
```

```swift
let material = ShaderMaterial(shader: .velocityShader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "VelocityShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = VelocityShader.defaultVertexShader,
    fragmentShader: String = VelocityShader.defaultFragmentShader,
    defines: [String: String] = [:],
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

### defines

```swift title="Declaration"
public var defines: [String: String]
```

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    uniform mat4 previousProjectionViewMatrix;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform float opacity;
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

Defined in `Sources/ThreePostprocessing/Shaders/VelocityShader.swift` and module `ThreePostprocessing`.

