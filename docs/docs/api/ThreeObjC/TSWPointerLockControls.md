---
title: "TSWPointerLockControls"
sidebar_label: "TSWPointerLockControls"
description: "Public class TSWPointerLockControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPointerLockControls: TSWObjectControls
```

## Initializers

### init

```swift title="Declaration"
public init(object: TSWObject3D, host: TSWControlsHost?)
```

## Properties

### isLocked

```swift title="Declaration"
@objc public var isLocked: Bool
```

### pointerSpeed

```swift title="Declaration"
@objc public var pointerSpeed: CGFloat
```

### minPolarAngle

```swift title="Declaration"
@objc public var minPolarAngle: CGFloat
```

### maxPolarAngle

```swift title="Declaration"
@objc public var maxPolarAngle: CGFloat
```

## Methods

### lock

```swift title="Declaration"
@objc public func lock()
```

### unlock

```swift title="Declaration"
@objc public func unlock()
```

### getObject

```swift title="Declaration"
@objc public func getObject() -> TSWObject3D
```

### moveForward

```swift title="Declaration"
@objc public func moveForward(_ distance: CGFloat)
```

### moveRight

```swift title="Declaration"
@objc public func moveRight(_ distance: CGFloat)
```

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

