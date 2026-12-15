---
title: "ColorifyShader"
sidebar_label: "ColorifyShader"
description: "Tints a sampled image with a configurable color."
---

```swift title="Declaration"
public struct ColorifyShader: Sendable
```

Tints a sampled image with a configurable color.

```js
const pass = new ShaderPass( ColorifyShader );
```

```swift
let pass = ShaderPass(shader: .colorify)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ColorifyShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ColorifyShader.defaultVertexShader,
    fragmentShader: String = ColorifyShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse` and `color`.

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
    varying vec2 vUv;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ColorifyShader.swift` and module `ThreePostprocessing`.

