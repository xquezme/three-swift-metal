---
title: "VerticalTiltShiftShader"
sidebar_label: "VerticalTiltShiftShader"
description: "The vertical tilt-shift blur shader definition for ShaderPass."
---

```swift title="Declaration"
public struct VerticalTiltShiftShader: Sendable
```

The vertical tilt-shift blur shader definition for `ShaderPass`.

Modulates a 9-tap vertical Gaussian blur by the vertical distance from `r`.

```js
const tiltShiftPass = new ShaderPass( VerticalTiltShiftShader );
```

```swift
let tiltShiftPass = ShaderPass(shader: .verticalTiltShift)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "VerticalTiltShiftShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = VerticalTiltShiftShader.defaultFragmentShader,
)
```

Creates the vertical tilt-shift shader definition.

- Parameters:
  - name: The shader name. Defaults to `"VerticalTiltShiftShader"`.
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

The shader uniforms: `tDiffuse`, `v`, and `r`.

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

The default fragment shader that applies the vertical blur.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/VerticalTiltShiftShader.swift` and module `ThreePostprocessing`.

