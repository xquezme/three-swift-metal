---
title: "DotScreenShader"
sidebar_label: "DotScreenShader"
description: "The dot screen shader definition for ShaderPass."
---

```swift title="Declaration"
public struct DotScreenShader: Sendable
```

The dot screen shader definition for `ShaderPass`.

Produces a rotated halftone-like dot pattern modulated by the source luminance.

```js
const dotScreenPass = new ShaderPass( DotScreenShader );
```

```swift
let dotScreenPass = ShaderPass(shader: .dotScreen)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "DotScreenShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = DotScreenShader.defaultFragmentShader,
)
```

Creates the dot screen shader definition.

- Parameters:
  - name: The shader name. Defaults to `"DotScreenShader"`.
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

The shader uniforms: `tDiffuse`, `tSize`, `center`, `angle`, and `scale`.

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
    uniform vec2 center;
```

The default fragment shader that draws the dot pattern.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/DotScreenShader.swift` and module `ThreePostprocessing`.

