---
title: "EdgeSplitModifier"
sidebar_label: "EdgeSplitModifier"
description: "Modifies a geometry by splitting faces at sharp edges."
---

```swift title="Declaration"
public final class EdgeSplitModifier
```

Modifies a geometry by splitting faces at sharp edges.

```js
const modifier = new EdgeSplitModifier();
geometry = modifier.modify( geometry, Math.PI * 0.4 );
```

```swift
let modifier = EdgeSplitModifier()
geometry = modifier.modify(geometry, CGFloat.pi * 0.4)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an edge split modifier.

## Methods

### modify

```swift title="Declaration"
public func modify(
    _ geometry: BufferGeometry,
    _ cutOffAngle: CGFloat,
    tryKeepNormals: Bool = true,
) -> BufferGeometry
```

Returns a new indexed geometry with sharp edges split.

Defined in `Sources/ThreeHelpers/Pipeline/Modifiers.swift` and module `ThreeHelpers`.

