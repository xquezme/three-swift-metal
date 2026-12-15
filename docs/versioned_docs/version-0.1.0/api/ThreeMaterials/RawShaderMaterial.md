---
title: "RawShaderMaterial"
sidebar_label: "RawShaderMaterial"
description: "A material for custom shaders without built-in shader prefix injection."
---

```swift title="Declaration"
open class RawShaderMaterial: ShaderMaterial
```

A material for custom shaders without built-in shader prefix injection.

```js
const material = new THREE.RawShaderMaterial( { vertexShader, fragmentShader } );
```

```swift
let material = RawShaderMaterial(parameters: .init(vertexShader: vertexShader, fragmentShader: fragmentShader))
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a material with default values.

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = ShaderMaterial.Parameters
```

The constructor parameters accepted by `RawShaderMaterial`.

Defined in `Sources/ThreeMaterials/RawShaderMaterial.swift` and module `ThreeMaterials`.

