---
title: "TSWObject3D"
sidebar_label: "TSWObject3D"
description: "An Objective-C compatible wrapper around a ThreeSwift scene graph object."
---

```swift title="Declaration"
public class TSWObject3D: NSObject
```

An Objective-C compatible wrapper around a ThreeSwift scene graph object.

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

The object name.

### visible

```swift title="Declaration"
@objc public var visible: Bool
```

Whether the object is visible.

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### type

```swift title="Declaration"
@objc public var type: String
```

### castShadow

```swift title="Declaration"
@objc public var castShadow: Bool
```

### receiveShadow

```swift title="Declaration"
@objc public var receiveShadow: Bool
```

### frustumCulled

```swift title="Declaration"
@objc public var frustumCulled: Bool
```

### renderOrder

```swift title="Declaration"
@objc public var renderOrder: Int
```

### matrixAutoUpdate

```swift title="Declaration"
@objc public var matrixAutoUpdate: Bool
```

### positionX

```swift title="Declaration"
@objc public var positionX: CGFloat
```

### positionY

```swift title="Declaration"
@objc public var positionY: CGFloat
```

### positionZ

```swift title="Declaration"
@objc public var positionZ: CGFloat
```

### rotationX

```swift title="Declaration"
@objc public var rotationX: CGFloat
```

### rotationY

```swift title="Declaration"
@objc public var rotationY: CGFloat
```

### rotationZ

```swift title="Declaration"
@objc public var rotationZ: CGFloat
```

### scaleX

```swift title="Declaration"
@objc public var scaleX: CGFloat
```

### scaleY

```swift title="Declaration"
@objc public var scaleY: CGFloat
```

### scaleZ

```swift title="Declaration"
@objc public var scaleZ: CGFloat
```

### childCount

```swift title="Declaration"
@objc public var childCount: Int
```

### parentObject

```swift title="Declaration"
@objc public var parentObject: TSWObject3D?
```

## Methods

### setPosition

```swift title="Declaration"
public func setPosition(x: CGFloat, y: CGFloat, z: CGFloat)
```

Sets the local position.

### setRotation

```swift title="Declaration"
public func setRotation(x: CGFloat, y: CGFloat, z: CGFloat)
```

Sets the local Euler rotation in degrees.

### setScale

```swift title="Declaration"
public func setScale(x: CGFloat, y: CGFloat, z: CGFloat)
```

Sets the local scale.

### addChild

```swift title="Declaration"
public func addChild(_ child: TSWObject3D)
```

Adds a child object.

### removeChild

```swift title="Declaration"
public func removeChild(_ child: TSWObject3D)
```

Removes a child object.

### getPosition

```swift title="Declaration"
@objc public func getPosition() -> TSWVector3
```

### getRotation

```swift title="Declaration"
@objc public func getRotation() -> TSWEuler
```

### getScale

```swift title="Declaration"
@objc public func getScale() -> TSWVector3
```

### setPosition (2)

```swift title="Declaration"
@objc(setPositionVector:) public func setPosition(_ position: TSWVector3)
```

### setRotation (2)

```swift title="Declaration"
@objc(setRotationVector:) public func setRotation(_ rotation: TSWEuler)
```

### setScale (2)

```swift title="Declaration"
@objc(setScaleVector:) public func setScale(_ scale: TSWVector3)
```

### getQuaternion

```swift title="Declaration"
@objc public func getQuaternion() -> TSWQuaternion
```

### setQuaternion

```swift title="Declaration"
@objc(setQuaternion:) public func setQuaternion(_ quaternion: TSWQuaternion)
```

### lookAtObject

```swift title="Declaration"
@objc(lookAtObjectX:y:z:) public func lookAtObject(x: CGFloat, y: CGFloat, z: CGFloat)
```

### child

```swift title="Declaration"
@objc(childAt:) public func child(at index: Int) -> TSWObject3D?
```

### removeFromParent

```swift title="Declaration"
@objc public func removeFromParent()
```

### updateMatrixWorld

```swift title="Declaration"
@objc public func updateMatrixWorld()
```

### updateMatrix

```swift title="Declaration"
@objc public func updateMatrix()
```

### getWorldPosition

```swift title="Declaration"
@objc public func getWorldPosition() -> TSWVector3
```

### localToWorld

```swift title="Declaration"
@objc(localToWorld:) public func localToWorld(_ point: TSWVector3) -> TSWVector3
```

### worldToLocal

```swift title="Declaration"
@objc(worldToLocal:) public func worldToLocal(_ point: TSWVector3) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

