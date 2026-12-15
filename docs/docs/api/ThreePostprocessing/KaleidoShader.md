---
title: "KaleidoShader"
sidebar_label: "KaleidoShader"
description: "Applies a kaleidoscope mirror effect around the image center."
---

```swift title="Declaration"
public struct KaleidoShader: Sendable
```

Applies a kaleidoscope mirror effect around the image center.

```js
const pass = new ShaderPass( KaleidoShader );
```

```swift
let pass = ShaderPass(shader: .kaleido)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "KaleidoShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = KaleidoShader.defaultVertexShader,
    fragmentShader: String = KaleidoShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse`, `sides`, and `angle`.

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

Defined in `Sources/ThreePostprocessing/Shaders/KaleidoShader.swift` and module `ThreePostprocessing`.

