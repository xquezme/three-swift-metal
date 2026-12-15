---
title: "CopyShader"
sidebar_label: "CopyShader"
description: "The full-screen copy shader definition for ShaderPass."
---

```swift title="Declaration"
public struct CopyShader: Sendable
```

The full-screen copy shader definition for `ShaderPass`.

The shader samples `tDiffuse` with `vUv` and multiplies the result by `opacity`. Both the
vertex and fragment stages fit the GLSL subset supported by `ThreeShaderTranspiler`.

```js
const copyPass = new ShaderPass( CopyShader );
```

```swift
let copyPass = ShaderPass(shader: .copy)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "CopyShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = CopyShader.defaultFragmentShader,
)
```

Creates the copy shader definition.

- Parameters:
  - name: The shader name. Defaults to `"CopyShader"`.
  - uniforms: Uniform values for the shader. Defaults to a placeholder `tDiffuse` texture
    and an `opacity` of `1`.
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

The shader uniforms: `tDiffuse` and `opacity`.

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

The default vertex shader that forwards `uv` to `vUv` and projects the quad.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform float opacity;
```

The default fragment shader that samples `tDiffuse` and scales it by `opacity`.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/CopyShader.swift` and module `ThreePostprocessing`.

