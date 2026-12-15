---
title: "BleachBypassShader"
sidebar_label: "BleachBypassShader"
description: "Applies a bleach bypass film look using luminance blending."
---

```swift title="Declaration"
public struct BleachBypassShader: Sendable
```

Applies a bleach bypass film look using luminance blending.

```js
const pass = new ShaderPass( BleachBypassShader );
```

```swift
let pass = ShaderPass(shader: .bleachBypass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BleachBypassShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = BleachBypassShader.defaultVertexShader,
    fragmentShader: String = BleachBypassShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse` and `opacity`.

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

Defined in `Sources/ThreePostprocessing/Shaders/BleachBypassShader.swift` and module `ThreePostprocessing`.

