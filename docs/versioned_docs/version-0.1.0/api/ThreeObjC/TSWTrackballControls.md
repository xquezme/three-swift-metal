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
@objc public var rotateSpeed: Float
```

### zoomSpeed

```swift title="Declaration"
@objc public var zoomSpeed: Float
```

### panSpeed

```swift title="Declaration"
@objc public var panSpeed: Float
```

### staticMoving

```swift title="Declaration"
@objc public var staticMoving: Bool
```

### minDistance

```swift title="Declaration"
@objc public var minDistance: Float
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: Float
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
@objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int)
```

### pointerMove

```swift title="Declaration"
@objc(pointerMoveX:y:) public func pointerMove(x: Float, y: Float)
```

### pointerUp

```swift title="Declaration"
@objc(pointerUpX:y:button:) public func pointerUp(x: Float, y: Float, button: Int)
```

### wheel

```swift title="Declaration"
@objc(wheelX:y:deltaY:) public func wheel(x: Float, y: Float, deltaY: Float)
```

Defined in `Sources/ThreeObjC/TSWControls.swift` and module `ThreeObjC`.

