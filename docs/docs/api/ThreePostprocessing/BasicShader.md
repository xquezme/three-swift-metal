---
title: "BasicShader"
sidebar_label: "BasicShader"
description: "Displays a solid red half-transparent color."
---

```swift title="Declaration"
public struct BasicShader: Sendable
```

Displays a solid red half-transparent color.

```js
const pass = new ShaderPass( BasicShader );
```

```swift
let pass = ShaderPass(shader: .basic)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BasicShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = BasicShader.defaultVertexShader,
    fragmentShader: String = BasicShader.defaultFragmentShader,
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
    void main() {
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    void main() {
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/BasicShader.swift` and module `ThreePostprocessing`.

