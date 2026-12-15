---
title: "TessellateModifier"
sidebar_label: "TessellateModifier"
description: "Modifies a geometry by breaking edges longer than a maximum length."
---

```swift title="Declaration"
public final class TessellateModifier
```

Modifies a geometry by breaking edges longer than a maximum length.

```js
const modifier = new TessellateModifier( 8, 6 );
geometry = modifier.modify( geometry );
```

```swift
let modifier = TessellateModifier(maxEdgeLength: 8, maxIterations: 6)
geometry = modifier.modify(geometry)
```

## Initializers

### init

```swift title="Declaration"
public init(maxEdgeLength: CGFloat = 0.1, maxIterations: Int = 6)
```

Creates a tessellation modifier.

## Properties

### maxEdgeLength

```swift title="Declaration"
public var maxEdgeLength: CGFloat
```

The maximum edge length.

### maxIterations

```swift title="Declaration"
public var maxIterations: Int
```

The maximum number of tessellation iterations.

## Methods

### modify

```swift title="Declaration"
public func modify(_ geometry: BufferGeometry) -> BufferGeometry
```

Returns a new non-indexed geometry with long edges subdivided.

Defined in `Sources/ThreeHelpers/Pipeline/Modifiers.swift` and module `ThreeHelpers`.

