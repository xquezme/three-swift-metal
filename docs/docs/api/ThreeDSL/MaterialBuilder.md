---
title: "MaterialBuilder"
sidebar_label: "MaterialBuilder"
description: "A result builder that produces a single material."
---

```swift title="Declaration"
public enum MaterialBuilder
```

A result builder that produces a single material.

Layer: `ThreeDSL`.

```js
const material = new THREE.MeshStandardMaterial( { color: 0x00ff00 } );
```

```swift
let mesh = Mesh(geometry: .box()) {
    .standard(color: 0x00ff00)
}
```

## Methods

### buildBlock

```swift title="Declaration"
public static func buildBlock(_ material: Material) -> Material
```

Produces the material from the block.

Layer: `ThreeDSL`.

### buildExpression

```swift title="Declaration"
public static func buildExpression(_ material: Material) -> Material
```

Accepts a material expression.

Layer: `ThreeDSL`.

Defined in `Sources/ThreeDSL/Builders/Builders.swift` and module `ThreeDSL`.

