---
title: "FocusShader"
sidebar_label: "FocusShader"
description: "A focus/DOF blur shader that samples a hexagonal neighborhood around each pixel."
---

```swift title="Declaration"
public struct FocusShader: Sendable
```

A focus/DOF blur shader that samples a hexagonal neighborhood around each pixel.

```js
const pass = new ShaderPass( FocusShader );
```

```swift
let pass = ShaderPass(shader: .focus)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "FocusShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = FocusShader.defaultVertexShader,
    fragmentShader: String = FocusShader.defaultFragmentShader,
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

The shader uniforms: `tDiffuse`, `screenWidth`, `screenHeight`, `sampleDistance`, and `waveFactor`.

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
    uniform float screenWidth;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/FocusShader.swift` and module `ThreePostprocessing`.

