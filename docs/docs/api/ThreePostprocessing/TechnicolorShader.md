---
title: "TechnicolorShader"
sidebar_label: "TechnicolorShader"
description: "The two-strip technicolor shader definition for ShaderPass."
---

```swift title="Declaration"
public struct TechnicolorShader: Sendable
```

The two-strip technicolor shader definition for `ShaderPass`.

Collapses the green and blue channels into a shared cyan-like value.

```js
const technicolorPass = new ShaderPass( TechnicolorShader );
```

```swift
let technicolorPass = ShaderPass(shader: .technicolor)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "TechnicolorShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = TechnicolorShader.defaultFragmentShader,
)
```

Creates the technicolor shader definition.

- Parameters:
  - name: The shader name. Defaults to `"TechnicolorShader"`.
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

The default fragment shader that mixes the green and blue channels.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/TechnicolorShader.swift` and module `ThreePostprocessing`.

