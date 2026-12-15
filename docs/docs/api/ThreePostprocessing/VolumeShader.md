---
title: "VolumeShader"
sidebar_label: "VolumeShader"
description: "Raycasting volume shader definition."
---

```swift title="Declaration"
public enum VolumeShader
```

Raycasting volume shader definition.

```js
const material = new ShaderMaterial( VolumeRenderShader1 );
```

```swift
let shader = VolumeShader.volumeRenderShader1
```

## Properties

### volumeRenderShader1

```swift title="Declaration"
public static var volumeRenderShader1: ShaderPass.Shader
```

### uniforms

```swift title="Declaration"
public static var uniforms: [String: Uniform]
```

### vertexShader

```swift title="Declaration"
public static let vertexShader = #"""
```

### fragmentShader

```swift title="Declaration"
public static let fragmentShader = #"""
```

Defined in `Sources/ThreePostprocessing/Shaders/VolumeShader.swift` and module `ThreePostprocessing`.

