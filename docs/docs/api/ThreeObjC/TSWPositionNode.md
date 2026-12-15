---
title: "TSWPositionNode"
sidebar_label: "TSWPositionNode"
description: "Public class TSWPositionNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPositionNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScope:) public init(scope: String)
```

## Properties

### geometry

```swift title="Declaration"
@objc public static let geometry = PositionNode.Scope.geometry.rawValue
```

### local

```swift title="Declaration"
@objc public static let local = PositionNode.Scope.local.rawValue
```

### world

```swift title="Declaration"
@objc public static let world = PositionNode.Scope.world.rawValue
```

### view

```swift title="Declaration"
@objc public static let view = PositionNode.Scope.view.rawValue
```

### worldDirection

```swift title="Declaration"
@objc public static let worldDirection = PositionNode.Scope.worldDirection.rawValue
```

### viewDirection

```swift title="Declaration"
@objc public static let viewDirection = PositionNode.Scope.viewDirection.rawValue
```

### scope

```swift title="Declaration"
@objc public var scope: String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

