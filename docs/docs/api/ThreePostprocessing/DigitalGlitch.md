---
title: "DigitalGlitch"
sidebar_label: "DigitalGlitch"
description: "Applies RGB displacement and noise for a digital glitch look."
---

```swift title="Declaration"
public struct DigitalGlitch: Sendable
```

Applies RGB displacement and noise for a digital glitch look.

```js
const pass = new ShaderPass( DigitalGlitch );
```

```swift
let pass = ShaderPass(shader: .digitalGlitch)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "DigitalGlitch",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = DigitalGlitch.defaultVertexShader,
    fragmentShader: String = DigitalGlitch.defaultFragmentShader,
    defines: [String: String] = [:],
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

The shader uniforms.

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
    uniform int byp;
```

The default fragment shader source.

### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions passed to the shader material.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Core/DigitalGlitch.swift` and module `ThreePostprocessing`.

