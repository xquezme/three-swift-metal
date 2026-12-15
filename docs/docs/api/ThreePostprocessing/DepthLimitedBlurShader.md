---
title: "DepthLimitedBlurShader"
sidebar_label: "DepthLimitedBlurShader"
description: "A depth-aware separable blur shader for SSAO-style effects."
---

```swift title="Declaration"
public struct DepthLimitedBlurShader: Sendable
```

A depth-aware separable blur shader for SSAO-style effects.

```js
const pass = new ShaderPass( DepthLimitedBlurShader );
```

```swift
let pass = ShaderPass(shader: .depthLimitedBlur)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "DepthLimitedBlurShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = DepthLimitedBlurShader.defaultVertexShader,
    fragmentShader: String = DepthLimitedBlurShader.defaultFragmentShader,
    defines: [String: String] = DepthLimitedBlurShader.defaultDefines,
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

The shader uniforms: `tDiffuse`, `size`, `sampleUvOffsets`, `sampleWeights`, `tDepth`, `cameraNear`, `cameraFar`, and `depthCutoff`.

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
    #include <common>
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    #include <common>
```

The default fragment shader source.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines = [
    "KERNEL_RADIUS": "4",
    "DEPTH_PACKING": "1",
    "PERSPECTIVE_CAMERA": "1",
]
```

The default preprocessor definitions.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/DepthLimitedBlurShader.swift` and module `ThreePostprocessing`.

