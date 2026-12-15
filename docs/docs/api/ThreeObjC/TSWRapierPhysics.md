---
title: "TSWRapierPhysics"
sidebar_label: "TSWRapierPhysics"
description: "Public class TSWRapierPhysics in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRapierPhysics: NSObject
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

### removeMesh

```swift title="Declaration"
@objc public func removeMesh(_ mesh: TSWMesh)
```

### setMeshPosition

```swift title="Declaration"
@objc public func setMeshPosition(_ mesh: TSWMesh, _ position: TSWVector3, index: Int)
```

### setMeshVelocity

```swift title="Declaration"
@objc public func setMeshVelocity(_ mesh: TSWMesh, _ velocity: TSWVector3, index: Int)
```

### applyImpulse

```swift title="Declaration"
@objc public func applyImpulse(_ mesh: TSWMesh, _ impulse: TSWVector3, index: Int)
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

