---
title: "BrightnessContrastShader"
sidebar_label: "BrightnessContrastShader"
description: "Adjusts the brightness and contrast of a sampled image."
---

```swift title="Declaration"
public struct BrightnessContrastShader: Sendable
```

Adjusts the brightness and contrast of a sampled image.

```js
const pass = new ShaderPass( BrightnessContrastShader );
```

```swift
let pass = ShaderPass(shader: .brightnessContrast)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BrightnessContrastShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = BrightnessContrastShader.defaultVertexShader,
    fragmentShader: String = BrightnessContrastShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse`, `brightness`, and `contrast`.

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

Defined in `Sources/ThreePostprocessing/Shaders/BrightnessContrastShader.swift` and module `ThreePostprocessing`.

