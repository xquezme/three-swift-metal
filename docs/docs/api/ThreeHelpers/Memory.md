---
title: "Memory"
sidebar_label: "Memory"
description: "The Memory tab with renderer resource counters and a graph."
---

```swift title="Declaration"
public final class Memory: InspectorTabBase
```

The Memory tab with renderer resource counters and a graph.

## Initializers

### init

```swift title="Declaration"
public init(options: TabOptions = TabOptions())
```

Creates the Memory tab.

## Properties

### graph

```swift title="Declaration"
public let graph: Graph
```

The total memory graph.

### memoryStats

```swift title="Declaration"
public let memoryStats: Item
```

The renderer info row.

### attributes

```swift title="Declaration"
public let attributes: Item
```

The buffer attributes row.

### geometries

```swift title="Declaration"
public let geometries: Item
```

The geometries row.

### indexAttributes

```swift title="Declaration"
public let indexAttributes: Item
```

The index attributes row.

### indirectStorageAttributes

```swift title="Declaration"
public let indirectStorageAttributes: Item
```

The indirect storage attributes row.

### programs

```swift title="Declaration"
public let programs: Item
```

The programs row.

### readbackBuffers

```swift title="Declaration"
public let readbackBuffers: Item
```

The readback buffers row.

### renderTargets

```swift title="Declaration"
public let renderTargets: Item
```

The render targets row.

### storageAttributes

```swift title="Declaration"
public let storageAttributes: Item
```

The storage attributes row.

### textures

```swift title="Declaration"
public let textures: Item
```

The textures row.

### uniformBuffers

```swift title="Declaration"
public let uniformBuffers: Item
```

The uniform buffers row.

## Methods

### updateGraph

```swift title="Declaration"
public func updateGraph(_ inspector: Inspector)
```

Adds the current memory total to the graph.

### updateText

```swift title="Declaration"
public func updateText(_ inspector: Inspector)
```

Updates the memory rows.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

