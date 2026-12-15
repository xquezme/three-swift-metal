---
title: "NodeCache"
sidebar_label: "NodeCache"
description: "Internal cache for data associated with nodes during a build."
---

```swift title="Declaration"
public final class NodeCache
```

Internal cache for data associated with nodes during a build.

## Initializers

### init

```swift title="Declaration"
public init(parent: NodeCache? = nil)
```

Creates a cache with an optional parent.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The cache identifier.

### parent

```swift title="Declaration"
public let parent: NodeCache?
```

An optional parent cache consulted on misses.

## Methods

### getData

```swift title="Declaration"
public func getData(_ node: Node) -> Any?
```

Returns cached data for a node.

### setData

```swift title="Declaration"
public func setData(_ node: Node, _ data: Any?)
```

Stores data for a node.

### clear

```swift title="Declaration"
public func clear()
```

Removes all cached entries.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

