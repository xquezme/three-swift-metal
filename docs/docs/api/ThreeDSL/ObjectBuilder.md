---
title: "ObjectBuilder"
sidebar_label: "ObjectBuilder"
description: "A result builder that collects scene-graph objects into an array of children."
---

```swift title="Declaration"
public enum ObjectBuilder
```

A result builder that collects scene-graph objects into an array of children.

Layer: `ThreeDSL`.

```js
const group = new THREE.Group();
group.add( meshA );
group.add( meshB );
```

```swift
let group = Group {
    meshA
    meshB
}
```

## Methods

### buildBlock

```swift title="Declaration"
public static func buildBlock(_ components: [Object3D]...) -> [Object3D]
```

Combines the objects produced by a block into a single child array.

Layer: `ThreeDSL`.

### buildExpression

```swift title="Declaration"
public static func buildExpression(_ expression: Object3D) -> [Object3D]
```

Accepts a single scene-graph object.

Layer: `ThreeDSL`.

### buildExpression (2)

```swift title="Declaration"
public static func buildExpression(_ expression: [Object3D]) -> [Object3D]
```

Accepts an array of scene-graph objects.

Layer: `ThreeDSL`.

### buildExpression (3)

```swift title="Declaration"
public static func buildExpression(_ expression: Object3D?) -> [Object3D]
```

Accepts an optional scene-graph object.

Layer: `ThreeDSL`.

### buildOptional

```swift title="Declaration"
public static func buildOptional(_ component: [Object3D]?) -> [Object3D]
```

Handles `if` statements without an `else` branch.

Layer: `ThreeDSL`.

### buildEither

```swift title="Declaration"
public static func buildEither(first component: [Object3D]) -> [Object3D]
```

Handles the `if` branch of an `if`/`else` statement.

Layer: `ThreeDSL`.

### buildEither (2)

```swift title="Declaration"
public static func buildEither(second component: [Object3D]) -> [Object3D]
```

Handles the `else` branch of an `if`/`else` statement.

Layer: `ThreeDSL`.

### buildArray

```swift title="Declaration"
public static func buildArray(_ components: [[Object3D]]) -> [Object3D]
```

Flattens the results of a loop.

Layer: `ThreeDSL`.

### buildLimitedAvailability

```swift title="Declaration"
public static func buildLimitedAvailability(_ component: [Object3D]) -> [Object3D]
```

Handles availability-checked blocks.

Layer: `ThreeDSL`.

### buildFinalResult

```swift title="Declaration"
public static func buildFinalResult(_ component: [Object3D]) -> [Object3D]
```

Produces the final child array for the block.

Layer: `ThreeDSL`.

Defined in `Sources/ThreeDSL/Builders/Builders.swift` and module `ThreeDSL`.

