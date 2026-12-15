---
title: "RGBShiftShader"
sidebar_label: "RGBShiftShader"
description: "The RGB shift shader definition for ShaderPass."
---

```swift title="Declaration"
public struct RGBShiftShader: Sendable
```

The RGB shift shader definition for `ShaderPass`.

Shifts the red and blue channels in opposite directions by `amount` at `angle`.

```js
const rgbShiftPass = new ShaderPass( RGBShiftShader );
```

```swift
let rgbShiftPass = ShaderPass(shader: .rgbShift)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "RGBShiftShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = RGBShiftShader.defaultFragmentShader,
)
```

Creates the RGB shift shader definition.

- Parameters:
  - name: The shader name. Defaults to `"RGBShiftShader"`.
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

The shader uniforms: `tDiffuse`, `amount`, and `angle`.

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

The default fragment shader that shifts the red and blue channels.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/RGBShiftShader.swift` and module `ThreePostprocessing`.

