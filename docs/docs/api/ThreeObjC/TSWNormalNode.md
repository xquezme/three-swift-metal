---
title: "TSWNormalNode"
sidebar_label: "TSWNormalNode"
description: "Public class TSWNormalNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNormalNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScope:) public init(scope: String)
```

## Properties

### geometry

```swift title="Declaration"
@objc public static let geometry = NormalNode.Scope.geometry.rawValue
```

### local

```swift title="Declaration"
@objc public static let local = NormalNode.Scope.local.rawValue
```

### view

```swift title="Declaration"
@objc public static let view = NormalNode.Scope.view.rawValue
```

### world

```swift title="Declaration"
@objc public static let world = NormalNode.Scope.world.rawValue
```

### scope

```swift title="Declaration"
@objc public var scope: String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

