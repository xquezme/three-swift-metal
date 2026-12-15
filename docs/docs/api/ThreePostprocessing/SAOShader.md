---
title: "SAOShader"
sidebar_label: "SAOShader"
description: "A scalable ambient obscurance shader used by scalable ambient obscurance passes."
---

```swift title="Declaration"
public struct SAOShader: Sendable
```

A scalable ambient obscurance shader used by scalable ambient obscurance passes.

```js
const material = new ShaderMaterial( SAOShader );
```

```swift
let pass = ShaderPass(shader: SAOShader().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SAOShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SAOShader.defaultVertexShader,
    fragmentShader: String = SAOShader.defaultFragmentShader,
    defines: [String: String] = SAOShader.defaultDefines,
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

The shader uniforms: `tDepth`, `tDiffuse`, `tNormal`, `size`, `cameraNear`,
`cameraFar`, `cameraProjectionMatrix`, `cameraInverseProjectionMatrix`, `scale`,
`intensity`, `bias`, `minResolution`, `kernelRadius`, and `randomSeed`.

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
    #include <common>
```

The default fragment shader source.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines = [
    "NUM_SAMPLES": "7",
    "NUM_RINGS": "4",
    "DIFFUSE_TEXTURE": "0",
    "PERSPECTIVE_CAMERA": "1",
]
```

The default preprocessor definitions.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SAOShader.swift` and module `ThreePostprocessing`.

