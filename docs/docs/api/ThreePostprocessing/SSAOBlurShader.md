---
title: "SSAOBlurShader"
sidebar_label: "SSAOBlurShader"
description: "A box blur shader for screen-space ambient occlusion results."
---

```swift title="Declaration"
public struct SSAOBlurShader: Sendable
```

A box blur shader for screen-space ambient occlusion results.

```js
const material = new ShaderMaterial( SSAOBlurShader );
```

```swift
let pass = ShaderPass(shader: SSAOBlurShader().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SSAOBlurShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SSAOBlurShader.defaultVertexShader,
    fragmentShader: String = SSAOBlurShader.defaultFragmentShader,
    defines: [String: String] = SSAOBlurShader.defaultDefines,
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

The shader uniforms: `tDiffuse` and `resolution`.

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
public static let defaultVertexShader = SSAOShader.defaultVertexShader
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
    uniform sampler2D tDiffuse;
```

The default fragment shader source.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines: [String: String] = [:]
```

The default preprocessor definitions.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SSAOShader.swift` and module `ThreePostprocessing`.

