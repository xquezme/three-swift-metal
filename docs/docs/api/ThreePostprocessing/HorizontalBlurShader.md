---
title: "HorizontalBlurShader"
sidebar_label: "HorizontalBlurShader"
description: "Applies a separable horizontal blur kernel."
---

```swift title="Declaration"
public struct HorizontalBlurShader: Sendable
```

Applies a separable horizontal blur kernel.

```js
const pass = new ShaderPass( HorizontalBlurShader );
```

```swift
let pass = ShaderPass(shader: .horizontalBlur)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "HorizontalBlurShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = HorizontalBlurShader.defaultVertexShader,
    fragmentShader: String = HorizontalBlurShader.defaultFragmentShader,
)
```

Creates the shader definition.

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

The shader uniforms: `tDiffuse` and `h`.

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

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D tDiffuse;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/HorizontalBlurShader.swift` and module `ThreePostprocessing`.

