---
title: "NodeFrame"
sidebar_label: "NodeFrame"
description: "Tracks frame timing and update scheduling for node graphs."
---

```swift title="Declaration"
public final class NodeFrame
```

Tracks frame timing and update scheduling for node graphs.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a node frame.

## Properties

### time

```swift title="Declaration"
public var time: Float = 0
```

The elapsed time in seconds.

### deltaTime

```swift title="Declaration"
public var deltaTime: Float = 0
```

The delta time in seconds.

### frameId

```swift title="Declaration"
public var frameId: Int = 0
```

The frame identifier.

### renderId

```swift title="Declaration"
public var renderId: Int = 0
```

The render identifier.

## Methods

### update

```swift title="Declaration"
public func update()
```

Advances the frame counters and invokes pending updates.

### updateNode

```swift title="Declaration"
public func updateNode(_ node: Node)
```

Invokes a node's update callback according to its update type.

### updateBeforeNode

```swift title="Declaration"
public func updateBeforeNode(_ node: Node)
```

Invokes a node's before-update callback according to its update type.

### updateAfterNode

```swift title="Declaration"
public func updateAfterNode(_ node: Node)
```

Invokes a node's after-update callback according to its update type.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

