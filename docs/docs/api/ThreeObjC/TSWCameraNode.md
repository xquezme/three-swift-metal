---
title: "TSWCameraNode"
sidebar_label: "TSWCameraNode"
description: "Public class TSWCameraNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCameraNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScope:) public init(scope: String)
```

## Properties

### position

```swift title="Declaration"
@objc public static let position = CameraNode.Scope.position.rawValue
```

### viewMatrix

```swift title="Declaration"
@objc public static let viewMatrix = CameraNode.Scope.viewMatrix.rawValue
```

### projectionMatrix

```swift title="Declaration"
@objc public static let projectionMatrix = CameraNode.Scope.projectionMatrix.rawValue
```

### normalMatrix

```swift title="Declaration"
@objc public static let normalMatrix = CameraNode.Scope.normalMatrix.rawValue
```

### scope

```swift title="Declaration"
@objc public var scope: String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

