---
title: "VignetteShader"
sidebar_label: "VignetteShader"
description: "The Eskil vignette shader definition for ShaderPass."
---

```swift title="Declaration"
public struct VignetteShader: Sendable
```

The Eskil vignette shader definition for `ShaderPass`.

Darkens the image toward the corners using `offset` and `darkness`.

```js
const vignettePass = new ShaderPass( VignetteShader );
```

```swift
let vignettePass = ShaderPass(shader: .vignette)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "VignetteShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = VignetteShader.defaultFragmentShader,
)
```

Creates the vignette shader definition.

- Parameters:
  - name: The shader name. Defaults to `"VignetteShader"`.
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

The shader uniforms: `tDiffuse`, `offset`, and `darkness`.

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
    uniform float offset;
```

The default fragment shader that applies the vignette.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/VignetteShader.swift` and module `ThreePostprocessing`.

