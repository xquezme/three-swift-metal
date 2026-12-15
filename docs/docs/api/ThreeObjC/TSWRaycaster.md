---
title: "TSWRaycaster"
sidebar_label: "TSWRaycaster"
description: "Public class TSWRaycaster in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRaycaster: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### ray

```swift title="Declaration"
@objc public var ray: TSWRay
```

### near

```swift title="Declaration"
@objc public var near: CGFloat
```

### far

```swift title="Declaration"
@objc public var far: CGFloat
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

## Methods

### set

```swift title="Declaration"
@objc(setOrigin:direction:) public func set(_ origin: TSWVector3, _ direction: TSWVector3)
```

### intersectObject

```swift title="Declaration"
@objc(intersectObject:recursive:) public func intersectObject(
    _ object: TSWObject3D,
    recursive: Bool,
) -> [TSWIntersection]
```

### intersectObjects

```swift title="Declaration"
@objc(intersectObjects:recursive:) public func intersectObjects(
    _ objects: [TSWObject3D],
    recursive: Bool,
) -> [TSWIntersection]
```

Defined in `Sources/ThreeObjC/Core/TSWCoreBufferAndRaycastFacades.swift` and module `ThreeObjC`.

