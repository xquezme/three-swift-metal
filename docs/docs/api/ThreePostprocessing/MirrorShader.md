---
title: "MirrorShader"
sidebar_label: "MirrorShader"
description: "Mirrors a sampled image across one of four sides."
---

```swift title="Declaration"
public struct MirrorShader: Sendable
```

Mirrors a sampled image across one of four sides.

```js
const pass = new ShaderPass( MirrorShader );
```

```swift
let pass = ShaderPass(shader: .mirror)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "MirrorShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = MirrorShader.defaultVertexShader,
    fragmentShader: String = MirrorShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse` and `side`.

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

Defined in `Sources/ThreePostprocessing/Shaders/MirrorShader.swift` and module `ThreePostprocessing`.

