---
title: "BlendShader"
sidebar_label: "BlendShader"
description: "Mixes two textures using a ratio and opacity."
---

```swift title="Declaration"
public struct BlendShader: Sendable
```

Mixes two textures using a ratio and opacity.

```js
const pass = new ShaderPass( BlendShader );
```

```swift
let pass = ShaderPass(shader: .blend)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BlendShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = BlendShader.defaultVertexShader,
    fragmentShader: String = BlendShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse1`, `tDiffuse2`, `mixRatio`, and `opacity`.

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
    uniform float opacity;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/BlendShader.swift` and module `ThreePostprocessing`.

