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
geometry.setDrawRange( 0, 12 );
```

```swift
geometry.setDrawRange(0, 12)
```

```js
geometry.setDrawRange( 0, 3 );
```

```swift
geometry.setDrawRange(0, 3)
```

## Properties

### start

```swift title="Declaration"
public var start: Int
```

The first vertex or index to render.

### count

```swift title="Declaration"
public var count: CGFloat
```

The number of vertices or indices to render. The default is infinity.

Defined in `Sources/ThreeGeometries/Core/GeometryTypes.swift` and module `ThreeGeometries`.

