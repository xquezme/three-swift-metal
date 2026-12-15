---
title: "Performance"
sidebar_label: "Performance"
description: "The Performance tab with call timing rows and graphs."
---

```swift title="Declaration"
public final class Performance: InspectorTabBase
```

The Performance tab with call timing rows and graphs.

## Initializers

### init

```swift title="Declaration"
public init(options: TabOptions = TabOptions())
```

Creates the Performance tab.

## Properties

### graph

```swift title="Declaration"
public let graph: Graph
```

The FPS, CPU, and GPU graph.

### frameStats

```swift title="Declaration"
public let frameStats: Item
```

The frame summary row.

### graphStats

```swift title="Declaration"
public let graphStats: Item
```

The graph summary row.

### miscellaneous

```swift title="Declaration"
public let miscellaneous: Item
```

The miscellaneous and idle row.

### graphFpsCounter

```swift title="Declaration"
public let graphFpsCounter: InspectorValueSpan
```

The graph FPS counter span.

## Methods

### resolveStats

```swift title="Declaration"
public func resolveStats(_ inspector: Inspector, _ stats: ObjectStats, _ budget: Double = .infinity)
```

Resolves stats rows for a call tree.

### updateGraph

```swift title="Declaration"
public func updateGraph(_ inspector: Inspector, _ frame: InspectorFrame?)
```

Adds the frame graph points.

### addNotInUse

```swift title="Declaration"
public func addNotInUse(_ cid: String, _ item: Item)
```

Marks a row as not in use for five seconds.

### updateNotInUse

```swift title="Declaration"
public func updateNotInUse(_ cid: String)
```

Updates a not-in-use countdown row.

### updateText

```swift title="Declaration"
public func updateText(_ inspector: Inspector, _ frame: InspectorFrame)
```

Updates the frame timing rows and graphs.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

