---
title: "SimplifyModifier"
sidebar_label: "SimplifyModifier"
description: "Simplifies indexed or non-indexed geometry by collapsing edges."
---

```swift title="Declaration"
public final class SimplifyModifier
```

Simplifies indexed or non-indexed geometry by collapsing edges.

```js
const geometry = await new SimplifyModifier().modify( source, 4 );
```

```swift
let geometry = try await SimplifyModifier().modify(source, 4)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### modify

```swift title="Declaration"
public func modify(_ geometry: BufferGeometry, _ count: Int) async throws -> BufferGeometry
```

Simplifies a geometry by removing approximately `count` vertices.

Defined in `Sources/ThreeHelpers/Pipeline/SimplifyModifier.swift` and module `ThreeHelpers`.

