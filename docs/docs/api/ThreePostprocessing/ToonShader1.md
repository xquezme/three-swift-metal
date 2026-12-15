---
title: "ToonShader1"
sidebar_label: "ToonShader1"
description: "Collection of stylized toon shaders."
---

```swift title="Declaration"
public struct ToonShader1: Sendable
```

Collection of stylized toon shaders.

```js
const pass = new ShaderPass( ToonShader1 );
```

```swift
let pass = ShaderPass(shader: ToonShader1().shader)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ToonShader1",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ToonShader1.defaultVertexShader,
    fragmentShader: String = ToonShader1.defaultFragmentShader,
)
```

Creates the Toon1 shader definition.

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

The shader uniforms.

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

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying vec3 vNormal;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 uBaseColor;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ToonShader.swift` and module `ThreePostprocessing`.

