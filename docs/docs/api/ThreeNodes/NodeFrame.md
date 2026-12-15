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
public var time: CGFloat = 0
```

The elapsed time in seconds.

### renderTarget

```swift title="Declaration"
public var renderTarget: AnyObject?
```

The active render target supplied by the renderer.

### canvasTarget

```swift title="Declaration"
public var canvasTarget: AnyObject?
```

The active canvas target supplied by the renderer.

### renderer

```swift title="Declaration"
public var renderer: (any WebGLNodesRenderer)?
```

The renderer adapter bound to this frame.

### material

```swift title="Declaration"
public var material: Material?
```

The material being built or rendered.

### camera

```swift title="Declaration"
public var camera: Object3D?
```

The active camera.

### object

```swift title="Declaration"
public var object: Object3D?
```

The active object.

### scene

```swift title="Declaration"
public var scene: Object3D?
```

The active scene.

### deltaTime

```swift title="Declaration"
public var deltaTime: CGFloat = 0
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

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

