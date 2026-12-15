---
title: "InstancedMeshGenerator"
sidebar_label: "InstancedMeshGenerator"
description: "Base class for generators that merge parts into one instanced mesh."
---

```swift title="Declaration"
open class InstancedMeshGenerator
```

Base class for generators that merge parts into one instanced mesh.

```js
const generator = new InstancedMeshGenerator( parameters, createGeometry, createMaterial, 'Props' );
const mesh = generator.build( placements );
```

```swift
let generator = InstancedMeshGenerator(parameters: [:], createGeometry: { _ in BoxGeometry(1, 1, 1) }, createMaterial: { MeshStandardMaterial() }, name: "Props")
let mesh = generator.build(placements)
```

## Initializers

### init

```swift title="Declaration"
public init(
    parameters: [String: Any] = [:],
    createGeometry: @escaping ([String: Any]) -> BufferGeometry,
    createMaterial: @escaping () -> Material,
    name: String,
    receiveShadow: Bool = true,
)
```

Creates an instanced mesh generator.

## Properties

### parameters

```swift title="Declaration"
public var parameters: [String: Any]
```

The active generator parameters.

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The generated merged geometry.

### material

```swift title="Declaration"
public var material: Material?
```

The generated material.

### mesh

```swift title="Declaration"
public var mesh: InstancedMesh?
```

The generated instanced mesh.

## Methods

### build

```swift title="Declaration"
open func build(_ placements: [Matrix4]) -> InstancedMesh
```

Builds or updates the instanced mesh for the given placement matrices.

### dispose

```swift title="Declaration"
open func dispose()
```

Releases generated geometry, material, and mesh resources.

Defined in `Sources/ThreeHelpers/Generators/CityGenerators.swift` and module `ThreeHelpers`.

