---
title: "OutputShader"
sidebar_label: "OutputShader"
description: "The output shader definition for OutputPass."
---

```swift title="Declaration"
public struct OutputShader: Sendable
```

The output shader definition for `OutputPass`.

Applies tone mapping and color space transfer using preprocessor defines. The fragment
shader supports the same `*_TONE_MAPPING` and `SRGB_TRANSFER` defines as Three.js.

```js
const outputPass = new OutputPass();
composer.addPass( outputPass );
```

```swift
let outputPass = OutputPass()
composer.addPass(outputPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "OutputShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = OutputShader.defaultFragmentShader,
    defines: [String: String] = [:],
)
```

Creates the output shader definition.

- Parameters:
  - name: The shader name. Defaults to `"OutputShader"`.
  - uniforms: Uniform values for the shader.
  - vertexShader: The vertex shader source.
  - fragmentShader: The fragment shader source.
  - defines: Preprocessor definitions.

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

The shader uniforms: `tDiffuse` and `toneMappingExposure`.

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

The preprocessor definitions selecting tone mapping and color transfer.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D tDiffuse;
```

The default fragment shader that applies tone mapping and output transfer.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/OutputShader.swift` and module `ThreePostprocessing`.

