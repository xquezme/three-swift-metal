---
title: "LuminosityShader"
sidebar_label: "LuminosityShader"
description: "Converts the sampled color to luminance."
---

```swift title="Declaration"
public struct LuminosityShader: Sendable
```

Converts the sampled color to luminance.

```js
const pass = new ShaderPass( LuminosityShader );
```

```swift
let pass = ShaderPass(shader: .luminosity)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "LuminosityShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = LuminosityShader.defaultVertexShader,
    fragmentShader: String = LuminosityShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse`.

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
    #include <common>
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/LuminosityShader.swift` and module `ThreePostprocessing`.

