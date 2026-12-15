---
title: "TSWJoltPhysics"
sidebar_label: "TSWJoltPhysics"
description: "Public class TSWJoltPhysics in ThreeObjC."
---

```swift title="Declaration"
public final class TSWJoltPhysics: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### addScene

```swift title="Declaration"
@objc public func addScene(_ scene: TSWObject3D)
```

### addMesh

```swift title="Declaration"
@objc public func addMesh(_ mesh: TSWMesh, mass: CGFloat, restitution: CGFloat)
```

### setMeshPosition

```swift title="Declaration"
@objc public func setMeshPosition(_ mesh: TSWMesh, _ position: TSWVector3, index: Int)
```

### setMeshVelocity

```swift title="Declaration"
@objc public func setMeshVelocity(_ mesh: TSWMesh, _ velocity: TSWVector3, index: Int)
```

### step

```swift title="Declaration"
@objc public func step(_ deltaTime: CGFloat)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWNativePhysics.swift` and module `ThreeObjC`.

