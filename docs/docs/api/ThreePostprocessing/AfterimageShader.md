---
title: "AfterimageShader"
sidebar_label: "AfterimageShader"
description: "The afterimage shader definition for ShaderPass."
---

```swift title="Declaration"
public struct AfterimageShader: Sendable
```

The afterimage shader definition for `ShaderPass`.

Mixes the previous frame (`tOld`) with the current frame (`tNew`) using `damp`.

```js
const afterimagePass = new AfterimagePass( 0.9 );
composer.addPass( afterimagePass );
```

```swift
let afterimagePass = AfterimagePass(damp: 0.9)
composer.addPass(afterimagePass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "AfterimageShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = AfterimageShader.defaultFragmentShader,
)
```

Creates the afterimage shader definition.

- Parameters:
  - name: The shader name. Defaults to `"AfterimageShader"`.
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

The shader uniforms: `damp`, `tOld`, and `tNew`.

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
    uniform float damp;
```

The default fragment shader that combines the old and new frames.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/AfterimageShader.swift` and module `ThreePostprocessing`.

