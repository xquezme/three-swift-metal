---
title: "GammaCorrectionShader"
sidebar_label: "GammaCorrectionShader"
description: "The gamma correction shader definition for ShaderPass."
---

```swift title="Declaration"
public struct GammaCorrectionShader: Sendable
```

The gamma correction shader definition for `ShaderPass`.

Applies the sRGB output transfer function to the sampled color.

```js
const gammaPass = new ShaderPass( GammaCorrectionShader );
```

```swift
let gammaPass = ShaderPass(shader: .gammaCorrection)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "GammaCorrectionShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = GammaCorrectionShader.defaultFragmentShader,
)
```

Creates the gamma correction shader definition.

- Parameters:
  - name: The shader name. Defaults to `"GammaCorrectionShader"`.
  - uniforms: Uniform values for the shader.
  - vertexShader: The vertex shader source.
  - fragmentShader: The fragment shader source.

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

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D tDiffuse;
```

The default fragment shader that applies the sRGB transfer function.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/GammaCorrectionShader.swift` and module `ThreePostprocessing`.

