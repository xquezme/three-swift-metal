---
title: "CSMShader"
sidebar_label: "CSMShader"
description: "Shader chunks and material factory for cascaded shadow maps."
---

```swift title="Declaration"
public enum CSMShader
```

Shader chunks and material factory for cascaded shadow maps.

```js
material.defines = CSMShader.shader;
```

```swift
material.defines = CSMShader.shader
```

## Properties

### lightsFragment

```swift title="Declaration"
public static let lightsFragment: String = """
    #if defined( USE_CSM ) && defined( CSM_CASCADES )
```

Shader chunk that adds cascade uniforms to the lights parser.

### shader

```swift title="Declaration"
public static let shader: [String: String] = [
    "USE_CSM": "1",
    "CSM_CASCADES": "3",
]
```

Shader define names used by CSM materials.

## Methods

### lightMaterial

```swift title="Declaration"
public static func lightMaterial(_ defines: [String: String] = [:]) -> ShaderMaterial
```

Creates a native shader material configured for cascade shadows.

Defined in `Sources/ThreeHelpers/Lights/CSMShader.swift` and module `ThreeHelpers`.

