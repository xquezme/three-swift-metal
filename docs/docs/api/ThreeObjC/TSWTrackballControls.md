---
title: "TSWTrackballControls"
sidebar_label: "TSWTrackballControls"
description: "Public class TSWTrackballControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTrackballControls: TSWObjectControls
```

## Initializers

### init

```swift title="Declaration"
public init(object: TSWObject3D, host: TSWControlsHost?)
```

## Properties

### target

```swift title="Declaration"
@objc public var target: TSWVector3
```

### rotateSpeed

```swift title="Declaration"
@objc public var rotateSpeed: CGFloat
```

### zoomSpeed

```swift title="Declaration"
@objc public var zoomSpeed: CGFloat
```

### panSpeed

```swift title="Declaration"
@objc public var panSpeed: CGFloat
```

### staticMoving

```swift title="Declaration"
@objc public var staticMoving: Bool
```

### minDistance

```swift title="Declaration"
@objc public var minDistance: CGFloat
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: CGFloat
```

## Methods

### update

```swift title="Declaration"
@objc public func update()
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### pointerDown

```swift title="Declaration"
@objc(pointerDownX:y:button:) public func pointerDown(x: CGFloat, y: CGFloat, button: Int)
```

### pointerMove

```swift title="Declaration"
@objc(pointerMoveX:y:) public func pointerMove(x: CGFloat, y: CGFloat)
```

### pointerUp

```swift title="Declaration"
@objc(pointerUpX:y:button:) public func pointerUp(x: CGFloat, y: CGFloat, button: Int)
```

### wheel

```swift title="Declaration"
@objc(wheelX:y:deltaY:) public func wheel(x: CGFloat, y: CGFloat, deltaY: CGFloat)
```

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

