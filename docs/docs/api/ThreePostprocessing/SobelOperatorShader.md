---
title: "SobelOperatorShader"
sidebar_label: "SobelOperatorShader"
description: "The Sobel edge detection shader definition for ShaderPass."
---

```swift title="Declaration"
public struct SobelOperatorShader: Sendable
```

The Sobel edge detection shader definition for `ShaderPass`.

Samples the red channel of a 3x3 neighborhood and outputs the gradient magnitude.

```js
const sobelPass = new ShaderPass( SobelOperatorShader );
```

```swift
let sobelPass = ShaderPass(shader: .sobelOperator)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SobelOperatorShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = SobelOperatorShader.defaultFragmentShader,
)
```

Creates the Sobel operator shader definition.

- Parameters:
  - name: The shader name. Defaults to `"SobelOperatorShader"`.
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

The shader uniforms: `tDiffuse` and `resolution`.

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

The default fragment shader that detects edges.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SobelOperatorShader.swift` and module `ThreePostprocessing`.

