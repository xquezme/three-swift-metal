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

Defined in `Sources/ThreeMaterials/Core/ShaderSource.swift` and module `ThreeMaterials`.

