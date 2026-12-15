---
title: "DOFMipMapShader"
sidebar_label: "DOFMipMapShader"
description: "Blends depth layers using mipmap-based depth of field."
---

```swift title="Declaration"
public struct DOFMipMapShader: Sendable
```

Blends depth layers using mipmap-based depth of field.

```js
const pass = new ShaderPass( DOFMipMapShader );
```

```swift
let pass = ShaderPass(shader: .dofMipMap)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "DOFMipMapShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = DOFMipMapShader.defaultVertexShader,
    fragmentShader: String = DOFMipMapShader.defaultFragmentShader,
    defines: [String: String] = [:],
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
    varying vec2 vUv;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform float focus;
```

The default fragment shader source.

### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions passed to the shader material.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/DOFMipMapShader.swift` and module `ThreePostprocessing`.

