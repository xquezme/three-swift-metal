---
title: "TSWNodeFrame"
sidebar_label: "TSWNodeFrame"
description: "Public class TSWNodeFrame in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeFrame: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### time

```swift title="Declaration"
@objc public var time: CGFloat
```

### deltaTime

```swift title="Declaration"
@objc public var deltaTime: CGFloat
```

### frameId

```swift title="Declaration"
@objc public var frameId: Int
```

### renderId

```swift title="Declaration"
@objc public var renderId: Int
```

### renderer

```swift title="Declaration"
@objc public var renderer: TSWWebGLNodesRenderer?
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial?
```

### camera

```swift title="Declaration"
@objc public var camera: TSWObject3D?
```

### object

```swift title="Declaration"
@objc public var object: TSWObject3D?
```

### scene

```swift title="Declaration"
@objc public var scene: TSWObject3D?
```

## Methods

### update

```swift title="Declaration"
@objc public func update()
```

### updateNode

```swift title="Declaration"
@objc(updateNode:) public func updateNode(_ node: TSWNode)
```

### updateBeforeNode

```swift title="Declaration"
@objc(updateBeforeNode:) public func updateBeforeNode(_ node: TSWNode)
```

### updateAfterNode

```swift title="Declaration"
@objc(updateAfterNode:) public func updateAfterNode(_ node: TSWNode)
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

