---
title: "SSAODepthShader"
sidebar_label: "SSAODepthShader"
description: "A depth visualization shader used by screen-space ambient occlusion passes."
---

```swift title="Declaration"
public struct SSAODepthShader: Sendable
```

A depth visualization shader used by screen-space ambient occlusion passes.

```js
const material = new ShaderMaterial( SSAODepthShader );
```

```swift
let pass = ShaderPass(shader: SSAODepthShader().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "SSAODepthShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = SSAODepthShader.defaultVertexShader,
    fragmentShader: String = SSAODepthShader.defaultFragmentShader,
    defines: [String: String] = SSAODepthShader.defaultDefines,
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

The shader uniforms: `tDepth`, `cameraNear`, and `cameraFar`.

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
    uniform sampler2D tDepth;
```

The default fragment shader source.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines = ["PERSPECTIVE_CAMERA": "1"]
```

The default preprocessor definitions.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/SSAOShader.swift` and module `ThreePostprocessing`.

