---
title: "TSWLOD"
sidebar_label: "TSWLOD"
description: "Public class TSWLOD in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLOD: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### autoUpdate

```swift title="Declaration"
@objc public var autoUpdate: Bool
```

### levelCount

```swift title="Declaration"
@objc public var levelCount: Int
```

## Methods

### addLevel

```swift title="Declaration"
@objc(addLevel:distance:) public func addLevel(_ object: TSWObject3D, _ distance: CGFloat)
```

### removeLevel

```swift title="Declaration"
@objc(removeLevelWithDistance:) public func removeLevel(distance: CGFloat) -> Bool
```

### updateObject

```swift title="Declaration"
@objc(updateObject:) public func updateObject(_ camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjects.swift` and module `ThreeObjC`.

