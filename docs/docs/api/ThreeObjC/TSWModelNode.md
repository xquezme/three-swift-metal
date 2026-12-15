---
title: "TSWModelNode"
sidebar_label: "TSWModelNode"
description: "Public class TSWModelNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWModelNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScope:) public init(scope: String)
```

## Properties

### worldMatrix

```swift title="Declaration"
@objc public static let worldMatrix = ModelNode.Scope.worldMatrix.rawValue
```

### viewMatrix

```swift title="Declaration"
@objc public static let viewMatrix = ModelNode.Scope.viewMatrix.rawValue
```

### normalMatrix

```swift title="Declaration"
@objc public static let normalMatrix = ModelNode.Scope.normalMatrix.rawValue
```

### position

```swift title="Declaration"
@objc public static let position = ModelNode.Scope.position.rawValue
```

### direction

```swift title="Declaration"
@objc public static let direction = ModelNode.Scope.direction.rawValue
```

### scale

```swift title="Declaration"
@objc public static let scale = ModelNode.Scope.scale.rawValue
```

### viewPosition

```swift title="Declaration"
@objc public static let viewPosition = ModelNode.Scope.viewPosition.rawValue
```

### scope

```swift title="Declaration"
@objc public var scope: String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

