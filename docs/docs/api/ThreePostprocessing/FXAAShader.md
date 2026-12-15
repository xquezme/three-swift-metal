---
title: "FXAAShader"
sidebar_label: "FXAAShader"
description: "The FXAA shader definition for ShaderPass."
---

```swift title="Declaration"
public struct FXAAShader: Sendable
```

The FXAA shader definition for `ShaderPass`.

Unrolls the edge search taps of the FXAA algorithm using the `resolution` uniform, which
stores one pixel in texture coordinates.

```js
const fxaaPass = new FXAAPass();
composer.addPass( fxaaPass );
```

```swift
let fxaaPass = FXAAPass()
composer.addPass(fxaaPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "FXAAShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = FXAAShader.defaultFragmentShader,
)
```

Creates the FXAA shader definition.

- Parameters:
  - name: The shader name. Defaults to `"FXAAShader"`.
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

The default fragment shader that applies FXAA.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/FXAAShader.swift` and module `ThreePostprocessing`.

