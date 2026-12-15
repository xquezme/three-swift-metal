---
title: "InspectorStatsData"
sidebar_label: "InspectorStatsData"
description: "Aggregated timing data for a call identifier."
---

```swift title="Declaration"
public final class InspectorStatsData
```

Aggregated timing data for a call identifier.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates empty statistics data.

## Properties

### cpu

```swift title="Declaration"
public var cpu: Double = 0
```

The average CPU time in milliseconds.

### gpu

```swift title="Declaration"
public var gpu: Double = 0
```

The average GPU time in milliseconds.

### total

```swift title="Declaration"
public var total: Double = 0
```

The average total time in milliseconds.

### initialized

```swift title="Declaration"
public var initialized: Bool = false
```

Whether initial values were stored.

### stats

```swift title="Declaration"
public var stats: [ObjectStats] = []
```

The recent samples.

### item

```swift title="Declaration"
public var item: Item?
```

The statistics item used by the performance tab.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

