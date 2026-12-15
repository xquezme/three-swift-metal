---
title: "HueSaturationShader"
sidebar_label: "HueSaturationShader"
description: "Adjusts hue and saturation in YIQ color space."
---

```swift title="Declaration"
public struct HueSaturationShader: Sendable
```

Adjusts hue and saturation in YIQ color space.

```js
const pass = new ShaderPass( HueSaturationShader );
```

```swift
let pass = ShaderPass(shader: .hueSaturation)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "HueSaturationShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = HueSaturationShader.defaultVertexShader,
    fragmentShader: String = HueSaturationShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse`, `hue`, and `saturation`.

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

Defined in `Sources/ThreePostprocessing/Shaders/HueSaturationShader.swift` and module `ThreePostprocessing`.

