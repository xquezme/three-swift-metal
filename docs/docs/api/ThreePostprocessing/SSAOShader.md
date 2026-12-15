---
title: "SSAOShader"
sidebar_label: "SSAOShader"
description: "A screen-space ambient occlusion shader."
---

```swift title="Declaration"
public struct SSAOShader: Sendable
```

A screen-space ambient occlusion shader.

```js
const material = new ShaderMaterial( SSAOShader );
```

```swift
let pass = ShaderPass(shader: SSAOShader().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SSAOShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SSAOShader.defaultVertexShader,
    fragmentShader: String = SSAOShader.defaultFragmentShader,
    defines: [String: String] = SSAOShader.defaultDefines,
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

The shader uniforms: `tNormal`, `tDepth`, `tNoise`, `kernel`, `cameraNear`,
`cameraFar`, `resolution`, `cameraProjectionMatrix`, `cameraInverseProjectionMatrix`,
`kernelRadius`, `minDistance`, and `maxDistance`.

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

### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions passed to the shader material.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying vec2 vUv;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
    uniform highp sampler2D tNormal;
```

The default fragment shader source.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines = [
    "PERSPECTIVE_CAMERA": "1",
    "KERNEL_SIZE": "32",
]
```

The default preprocessor definitions.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SSAOShader.swift` and module `ThreePostprocessing`.

