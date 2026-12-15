---
title: "FreiChenShader"
sidebar_label: "FreiChenShader"
description: "A Frei-Chen edge detection shader."
---

```swift title="Declaration"
public struct FreiChenShader: Sendable
```

A Frei-Chen edge detection shader.

```js
const pass = new ShaderPass( FreiChenShader );
```

```swift
let pass = ShaderPass(shader: .freiChen)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "FreiChenShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = FreiChenShader.defaultVertexShader,
    fragmentShader: String = FreiChenShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse` and `aspect`.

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

Defined in `Sources/ThreePostprocessing/Shaders/FreiChenShader.swift` and module `ThreePostprocessing`.

