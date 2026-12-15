---
title: "MaterialArrayBuilder"
sidebar_label: "MaterialArrayBuilder"
description: "A result builder that collects materials into an array."
---

```swift title="Declaration"
public enum MaterialArrayBuilder
```

A result builder that collects materials into an array.

Layer: `ThreeDSL`.

```js
const materials = [
  new THREE.MeshBasicMaterial( { color: 0xff0000 } ),
  new THREE.MeshBasicMaterial( { color: 0x0000ff } )
];
```

```swift
let materials = Material.array {
    Material.basic(color: 0xff0000)
    Material.basic(color: 0x0000ff)
}
```

## Methods

### buildBlock

```swift title="Declaration"
public static func buildBlock(_ components: [Material]...) -> [Material]
```

Combines the materials produced by a block into a single array.

Layer: `ThreeDSL`.

### buildExpression

```swift title="Declaration"
public static func buildExpression(_ material: Material) -> [Material]
```

Accepts a single material.

Layer: `ThreeDSL`.

### buildExpression (2)

```swift title="Declaration"
public static func buildExpression(_ materials: [Material]) -> [Material]
```

Accepts an array of materials.

Layer: `ThreeDSL`.

### buildOptional

```swift title="Declaration"
public static func buildOptional(_ component: [Material]?) -> [Material]
```

Handles `if` statements without an `else` branch.

Layer: `ThreeDSL`.

### buildEither

```swift title="Declaration"
public static func buildEither(first component: [Material]) -> [Material]
```

Handles the `if` branch of an `if`/`else` statement.

Layer: `ThreeDSL`.

### buildEither (2)

```swift title="Declaration"
public static func buildEither(second component: [Material]) -> [Material]
```

Handles the `else` branch of an `if`/`else` statement.

Layer: `ThreeDSL`.

### buildArray

```swift title="Declaration"
public static func buildArray(_ components: [[Material]]) -> [Material]
```

Flattens the results of a loop.

Layer: `ThreeDSL`.

### buildLimitedAvailability

```swift title="Declaration"
public static func buildLimitedAvailability(_ component: [Material]) -> [Material]
```

Handles availability-checked blocks.

Layer: `ThreeDSL`.

### buildFinalResult

```swift title="Declaration"
public static func buildFinalResult(_ component: [Material]) -> [Material]
```

Produces the final material array for the block.

Layer: `ThreeDSL`.

Defined in `Sources/ThreeDSL/Builders/Builders.swift` and module `ThreeDSL`.

