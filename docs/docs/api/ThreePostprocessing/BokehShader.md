---
title: "BokehShader"
sidebar_label: "BokehShader"
description: "The depth-of-field bokeh shader definition for BokehPass."
---

```swift title="Declaration"
public struct BokehShader: Sendable
```

The depth-of-field bokeh shader definition for `BokehPass`.

Samples an RGBA-packed depth texture and blurs the color texture with a 41-tap bokeh kernel
controlled by `focus`, `aperture`, and `maxblur`.

```js
const bokehPass = new BokehPass( scene, camera, {
  focus: 500,
  aperture: 5,
  maxblur: 0.01
} );
composer.addPass( bokehPass );
```

```swift
let bokehPass = BokehPass(scene: scene, camera: camera, focus: 500, aperture: 5, maxblur: 0.01)
composer.addPass(bokehPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BokehShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = BokehShader.defaultFragmentShader,
    defines: [String: String] = BokehShader.defaultDefines,
)
```

Creates the bokeh shader definition.

- Parameters:
  - name: The shader name. Defaults to `"BokehShader"`.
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

The shader uniforms: `tColor`, `tDepth`, `focus`, `aspect`, `aperture`, `maxblur`,
`nearClip`, and `farClip`.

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

Preprocessor definitions describing depth packing and projection.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = BokehShaderSource.fragmentShader()
```

The default fragment shader that applies the bokeh blur.

### defaultDefines

```swift title="Declaration"
public static let defaultDefines = [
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

Defined in `Sources/ThreePostprocessing/Shaders/BokehShader.swift` and module `ThreePostprocessing`.

