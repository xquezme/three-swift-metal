---
title: "LuminosityHighPassShader"
sidebar_label: "LuminosityHighPassShader"
description: "The luminosity high pass shader definition for UnrealBloomPass."
---

```swift title="Declaration"
public struct LuminosityHighPassShader: Sendable
```

The luminosity high pass shader definition for `UnrealBloomPass`.

Keeps pixels whose luminance passes `luminosityThreshold` within `smoothWidth`, replacing
darker pixels with `defaultColor` at `defaultOpacity`.

```js
const bloomPass = new UnrealBloomPass( resolution, 1.5, 0.4, 0.85 );
composer.addPass( bloomPass );
```

```swift
let bloomPass = UnrealBloomPass(resolution: resolution, strength: 1.5, radius: 0.4, threshold: 0.85)
composer.addPass(bloomPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "LuminosityHighPassShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
    fragmentShader: String = LuminosityHighPassShader.defaultFragmentShader,
)
```

Creates the luminosity high pass shader definition.

- Parameters:
  - name: The shader name. Defaults to `"LuminosityHighPassShader"`.
  - uniforms: Uniform values for the shader.
  - vertexShader: The vertex shader source.
  - fragmentShader: The fragment shader source.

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

The shader uniforms: `tDiffuse`, `luminosityThreshold`, `smoothWidth`,
`defaultColor`, and `defaultOpacity`.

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

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D tDiffuse;
```

The default fragment shader that performs the luminosity high pass.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/LuminosityHighPassShader.swift` and module `ThreePostprocessing`.

