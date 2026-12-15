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
@objc public var pointerSpeed: Float
```

### minPolarAngle

```swift title="Declaration"
@objc public var minPolarAngle: Float
```

### maxPolarAngle

```swift title="Declaration"
@objc public var maxPolarAngle: Float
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
@objc public func moveForward(_ distance: Float)
```

### moveRight

```swift title="Declaration"
@objc public func moveRight(_ distance: Float)
```

Defined in `Sources/ThreeObjC/TSWControls.swift` and module `ThreeObjC`.

