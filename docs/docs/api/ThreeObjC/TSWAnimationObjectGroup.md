---
title: "TSWAnimationObjectGroup"
sidebar_label: "TSWAnimationObjectGroup"
description: "Public class TSWAnimationObjectGroup in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationObjectGroup: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(objects: [TSWObject3D])
```

## Properties

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### nCachedObjects

```swift title="Declaration"
@objc public var nCachedObjects: Int
```

### objectCount

```swift title="Declaration"
@objc public var objectCount: Int
```

### inUseObjectCount

```swift title="Declaration"
@objc public var inUseObjectCount: Int
```

### bindingsPerObject

```swift title="Declaration"
@objc public var bindingsPerObject: Int
```

## Methods

### add

```swift title="Declaration"
public func add(_ object: TSWObject3D)
```

### addObjects

```swift title="Declaration"
public func addObjects(_ objects: [TSWObject3D])
```

### remove

```swift title="Declaration"
public func remove(_ object: TSWObject3D)
```

### removeObjects

```swift title="Declaration"
public func removeObjects(_ objects: [TSWObject3D])
```

### uncache

```swift title="Declaration"
public func uncache(_ object: TSWObject3D)
```

### uncacheObjects

```swift title="Declaration"
public func uncacheObjects(_ objects: [TSWObject3D])
```

### subscribePath

```swift title="Declaration"
public func subscribePath(_ path: String) -> TSWPropertyBindingList
```

### unsubscribePath

```swift title="Declaration"
public func unsubscribePath(_ path: String)
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

