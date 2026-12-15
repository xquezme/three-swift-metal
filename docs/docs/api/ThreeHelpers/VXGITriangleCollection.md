---
title: "VXGITriangleCollection"
sidebar_label: "VXGITriangleCollection"
description: "The flat world-space triangle records and triangle count."
---

```swift title="Declaration"
public struct VXGITriangleCollection: Sendable
```

The flat world-space triangle records and triangle count.

## Initializers

### init

```swift title="Declaration"
public init(data: [CGFloat] = [], count: Int? = nil)
```

## Properties

### data

```swift title="Declaration"
public var data: [CGFloat]
```

The triangle records with `TRIANGLE_STRIDE` floats per triangle.

### count

```swift title="Declaration"
public var count: Int
```

The number of triangle records.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

