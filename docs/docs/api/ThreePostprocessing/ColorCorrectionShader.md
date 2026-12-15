---
title: "ColorCorrectionShader"
sidebar_label: "ColorCorrectionShader"
description: "The color correction shader definition for ShaderPass."
---

```swift title="Declaration"
public struct ColorCorrectionShader: Sendable
```

The color correction shader definition for `ShaderPass`.

Applies `mulRGB * pow(rgb + addRGB, powRGB)` to the sampled color.

```js
const colorCorrectionPass = new ShaderPass( ColorCorrectionShader );
```

```swift
let colorCorrectionPass = ShaderPass(shader: .colorCorrection)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ColorCorrectionShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = ColorCorrectionShader.defaultFragmentShader,
)
```

Creates the color correction shader definition.

- Parameters:
  - name: The shader name. Defaults to `"ColorCorrectionShader"`.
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

The shader uniforms: `tDiffuse`, `powRGB`, `mulRGB`, and `addRGB`.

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

The default fragment shader that applies the color correction.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ColorCorrectionShader.swift` and module `ThreePostprocessing`.

