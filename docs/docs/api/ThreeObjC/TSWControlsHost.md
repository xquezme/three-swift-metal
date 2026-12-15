---
title: "TSWControlsHost"
sidebar_label: "TSWControlsHost"
description: "Public class TSWControlsHost in ThreeObjC."
---

```swift title="Declaration"
public final class TSWControlsHost: NSObject, ControlsHost
```

## Initializers

### init

```swift title="Declaration"
@objc public init(width: CGFloat, height: CGFloat)
```

## Properties

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

### cursor

```swift title="Declaration"
@objc public var cursor: String = "auto"
@objc public var pointerLocked: Bool = false
```

### pendingPointerCaptures

```swift title="Declaration"
public var pendingPointerCaptures = Set<Int>()
```

### bounds

```swift title="Declaration"
public var bounds: ControlsRect
```

### isPointerLocked

```swift title="Declaration"
public var isPointerLocked: Bool
```

## Methods

### setCursor

```swift title="Declaration"
public func setCursor(_ cursor: String)
```

### setPointerCapture

```swift title="Declaration"
public func setPointerCapture(_ pointerId: Int)
```

### releasePointerCapture

```swift title="Declaration"
public func releasePointerCapture(_ pointerId: Int)
```

### requestPointerLock

```swift title="Declaration"
public func requestPointerLock(unadjustedMovement: Bool)
```

### exitPointerLock

```swift title="Declaration"
public func exitPointerLock()
```

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

