---
title: "TSWInteractiveGroup"
sidebar_label: "TSWInteractiveGroup"
description: "Public class TSWInteractiveGroup in ThreeObjC."
---

```swift title="Declaration"
public final class TSWInteractiveGroup: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### listening

```swift title="Declaration"
@objc public var listening: Bool
```

### hasIntersected

```swift title="Declaration"
@objc public var hasIntersected: Bool
```

### lastEventType

```swift title="Declaration"
@objc public var lastEventType: String?
```

## Methods

### listenToPointerEvents

```swift title="Declaration"
@objc(listenToPointerEventsWithCamera:) public func listenToPointerEvents(camera: TSWPerspectiveCamera)
```

### disconnectPointerEvents

```swift title="Declaration"
@objc public func disconnectPointerEvents()
```

### onPointerEvent

```swift title="Declaration"
@objc(onPointerEventX:y:type:) public func onPointerEvent(_ x: CGFloat, _ y: CGFloat, type: String) -> TSWObject3D?
```

### listenToXRControllerEvents

```swift title="Declaration"
@objc(listenToXRControllerEventsWithController:) public func listenToXRControllerEvents(_ controller: TSWObject3D)
```

### disconnectXrControllerEvents

```swift title="Declaration"
@objc(disconnectXrControllerEventsWithController:) public func disconnectXrControllerEvents(
    _ controller: TSWObject3D
)
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

Defined in `Sources/ThreeObjC/Helpers/TSWInteractiveGroup.swift` and module `ThreeObjC`.

