---
title: "FilmShader"
sidebar_label: "FilmShader"
description: "The film grain shader definition for ShaderPass."
---

```swift title="Declaration"
public struct FilmShader: Sendable
```

The film grain shader definition for `ShaderPass`.

Adds animated noise to the sampled color with an optional grayscale conversion.

```js
const filmPass = new ShaderPass( FilmShader );
```

```swift
let filmPass = ShaderPass(shader: .film)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "FilmShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = FilmShader.defaultFragmentShader,
)
```

Creates the film grain shader definition.

- Parameters:
  - name: The shader name. Defaults to `"FilmShader"`.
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

The shader uniforms: `tDiffuse`, `time`, `intensity`, and `grayscale`.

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
    uniform float intensity;
```

The default fragment shader that adds film grain.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/FilmShader.swift` and module `ThreePostprocessing`.

