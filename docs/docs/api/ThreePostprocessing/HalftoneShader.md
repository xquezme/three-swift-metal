---
title: "HalftoneShader"
sidebar_label: "HalftoneShader"
description: "The RGB halftone shader definition for HalftonePass."
---

```swift title="Declaration"
public struct HalftoneShader: Sendable
```

The RGB halftone shader definition for `HalftonePass`.

Shape codes are `1` dot, `2` ellipse, `3` line, `4` square, and `5` diamond. Blending
modes are `1` linear, `2` multiply, `3` add, `4` lighter, and `5` darker.

```js
const halftonePass = new HalftonePass( { shape: 1, radius: 4 } );
composer.addPass( halftonePass );
```

```swift
let halftonePass = HalftonePass(params: HalftonePass.Parameters(shape: 1, radius: 4))
composer.addPass(halftonePass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "HalftoneShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = HalftoneShader.defaultVertexShader,
    fragmentShader: String = HalftoneShader.defaultFragmentShader,
)
```

Creates the halftone shader definition.

- Parameters:
  - name: The shader name. Defaults to `"HalftoneShader"`.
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

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = HalftoneShaderSource.defaultFragmentShader
```

The default fragment shader that draws the RGB halftone pattern.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying vec2 vUV;
```

The default vertex shader that forwards `uv` to `vUV`.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/HalftoneShader.swift` and module `ThreePostprocessing`.

