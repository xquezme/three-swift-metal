---
title: "VolumeRenderShader1"
sidebar_label: "VolumeRenderShader1"
description: "The volume ray-march shader definition for volume rendering."
---

```swift title="Declaration"
public struct VolumeRenderShader1: Sendable
```

The volume ray-march shader definition for volume rendering.

```js
const material = new ShaderMaterial( VolumeRenderShader1 );
```

```swift
let material = ShaderMaterial(parameters: .init(vertexShader: VolumeRenderShader1().vertexShader, fragmentShader: VolumeRenderShader1().fragmentShader, uniforms: VolumeRenderShader1().uniforms))
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "VolumeRenderShader1",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = VolumeRenderShader1.defaultVertexShader,
    fragmentShader: String = VolumeRenderShader1.defaultFragmentShader,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = #"""
    varying vec3 v_position;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = #"""
    precision highp float;
```

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

Defined in `Sources/ThreePostprocessing/Core/VolumeRenderShader1.swift` and module `ThreePostprocessing`.

