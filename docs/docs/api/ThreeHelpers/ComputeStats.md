---
title: "ComputeStats"
sidebar_label: "ComputeStats"
description: "Statistics for one compute dispatch."
---

```swift title="Declaration"
public final class ComputeStats: ObjectStats
```

Statistics for one compute dispatch.

```js
const stats = new ComputeStats( 'compute:f1', computeNode );
```

```swift
let stats = ComputeStats(uid: "compute:f1", computeNode: computeNode)
```

## Initializers

### init

```swift title="Declaration"
public init(uid: String, computeNode: AnyObject? = nil)
```

Creates compute statistics.

## Properties

### computeNode

```swift title="Declaration"
public let computeNode: AnyObject?
```

The inspected compute node.

### isComputeStats

```swift title="Declaration"
public override var isComputeStats: Bool
```

Whether these statistics describe a compute call.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

