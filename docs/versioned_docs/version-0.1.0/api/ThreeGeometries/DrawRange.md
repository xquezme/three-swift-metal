---
title: "DrawRange"
sidebar_label: "DrawRange"
description: "The active range of a geometry to render."
---

```swift title="Declaration"
public struct DrawRange: Sendable, Equatable, Hashable
```

The active range of a geometry to render.

```js
geometry.setDrawRange( 0, 3 );
```

```swift
geometry.setDrawRange(0, 3)
```

## Initializers

### init

```swift title="Declaration"
public init(start: Int = 0, count: Float = .infinity)
```

## Properties

### start

```swift title="Declaration"
public var start: Int
```

The first vertex or index to render.

### count

```swift title="Declaration"
public var count: Float
```

The number of vertices or indices to render. The default is infinity.

Defined in `Sources/ThreeGeometries/GeometryTypes.swift` and module `ThreeGeometries`.

