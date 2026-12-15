---
title: "InspectorFrame"
sidebar_label: "InspectorFrame"
description: "One frame recorded by the renderer inspector."
---

```swift title="Declaration"
public final class InspectorFrame: InspectorStatsContainer
```

One frame recorded by the renderer inspector.

```js
const frame = { frameId: 1, children: [], renders: [], computes: [] };
```

```swift
let frame = InspectorFrame(frameId: 1, startTime: 0)
```

## Initializers

### init

```swift title="Declaration"
public init(frameId: Int, startTime: Double)
```

Creates a frame.

## Properties

### frameId

```swift title="Declaration"
public let frameId: Int
```

The frame identifier.

### resolvedCompute

```swift title="Declaration"
public var resolvedCompute: Bool = false
```

Whether compute timestamps are resolved.

### resolvedRender

```swift title="Declaration"
public var resolvedRender: Bool = false
```

Whether render timestamps are resolved.

### deltaTime

```swift title="Declaration"
public var deltaTime: Double = 0
```

The time since the previous rendered frame in milliseconds.

### startTime

```swift title="Declaration"
public let startTime: Double
```

The start timestamp in milliseconds.

### finishTime

```swift title="Declaration"
public var finishTime: Double = 0
```

The finish timestamp in milliseconds.

### miscellaneous

```swift title="Declaration"
public var miscellaneous: Double = 0
```

The time not spent in recorded calls in milliseconds.

### renders

```swift title="Declaration"
public var renders: [RenderStats] = []
```

The top-level render calls.

### computes

```swift title="Declaration"
public var computes: [ComputeStats] = []
```

The top-level compute calls.

### cpu

```swift title="Declaration"
public var cpu: Double = 0
```

The total CPU time in milliseconds.

### gpu

```swift title="Declaration"
public var gpu: Double = 0
```

The total GPU time in milliseconds.

### total

```swift title="Declaration"
public var total: Double = 0
```

The total time in milliseconds.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

