---
title: "Materials"
sidebar_label: "Materials"
description: "Registry of the built-in material types."
---

```swift title="Declaration"
public enum Materials
```

Registry of the built-in material types.

```js
const material = new THREE.MeshBasicMaterial();
```

```swift
let material = Materials.create("MeshBasicMaterial")
```

## Properties

### typeNames

```swift title="Declaration"
public static let typeNames: [String] = [
    "Material",
    "MeshBasicMaterial",
    "MeshDepthMaterial",
    "MeshDistanceMaterial",
    "MeshLambertMaterial",
    "MeshMatcapMaterial",
    "MeshNormalMaterial",
    "MeshPhongMaterial",
    "MeshPhysicalMaterial",
    "MeshStandardMaterial",
    "MeshToonMaterial",
    "PointsMaterial",
    "LineBasicMaterial",
    "LineDashedMaterial",
    "SpriteMaterial",
    "ShadowMaterial",
    "ShaderMaterial",
    "RawShaderMaterial",
]
```

The Three.js type name for each supported built-in material class.

## Methods

### create

```swift title="Declaration"
public static func create(_ type: String) -> Material?
```

Creates a built-in material instance for the given Three.js type name.

Defined in `Sources/ThreeMaterials/Core/Materials.swift` and module `ThreeMaterials`.

