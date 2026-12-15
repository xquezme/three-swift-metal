---
title: "ObjectStats"
sidebar_label: "ObjectStats"
description: "Timing statistics for one render or compute call."
---

```swift title="Declaration"
public class ObjectStats: InspectorStatsContainer
```

Timing statistics for one render or compute call.

```js
const stats = new ObjectStats( 'node:f1', 'Node' );
```

```swift
let stats = ObjectStats(uid: "node:f1", name: "Node")
```

## Initializers

### init

```swift title="Declaration"
public init(uid: String, name: String)
```

Creates statistics for a call.

## Properties

### uid

```swift title="Declaration"
public let uid: String
```

The unique call identifier.

### cid

```swift title="Declaration"
public let cid: String
```

The call identifier without the frame suffix.

### name

```swift title="Declaration"
public var name: String
```

The display name.

### timestamp

```swift title="Declaration"
public var timestamp: Double = 0
```

The start timestamp in milliseconds.

### cpu

```swift title="Declaration"
public var cpu: Double = 0
```

The CPU time in milliseconds.

### gpu

```swift title="Declaration"
public var gpu: Double = 0
```

The GPU time in milliseconds.

### fps

```swift title="Declaration"
public var fps: Double = 0
```

The frames per second.

### gpuNotAvailable

```swift title="Declaration"
public var gpuNotAvailable: Bool = false
```

Whether the GPU time is unavailable.

### parent

```swift title="Declaration"
public weak var parent: InspectorStatsContainer?
```

The parent container.

### isRenderStats

```swift title="Declaration"
public var isRenderStats: Bool
```

Whether these statistics describe a render call.

### isComputeStats

```swift title="Declaration"
public var isComputeStats: Bool
```

Whether these statistics describe a compute call.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

