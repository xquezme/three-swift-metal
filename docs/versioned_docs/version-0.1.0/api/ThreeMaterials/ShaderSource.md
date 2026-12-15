---
title: "ShaderSource"
sidebar_label: "ShaderSource"
description: "The shader source passed to a material's onBeforeCompile callback."
---

```swift title="Declaration"
public struct ShaderSource: Sendable, Equatable
```

The shader source passed to a material's `onBeforeCompile` callback.

```js
material.onBeforeCompile = ( shader ) => {
  shader.vertexShader = '// custom\n' + shader.vertexShader;
};
```

```swift
material.onBeforeCompile = { shader in
    shader.vertexShader = "// custom\n" + shader.vertexShader
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    vertexShader: String = "",
    fragmentShader: String = "",
    defines: [String: String] = [:]
)
```

Creates a shader source value.

## Properties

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

Shader preprocessor definitions.

Defined in `Sources/ThreeMaterials/ShaderSource.swift` and module `ThreeMaterials`.

