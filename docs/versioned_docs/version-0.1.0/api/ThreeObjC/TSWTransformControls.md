---
title: "TSWTransformControls"
sidebar_label: "TSWTransformControls"
description: "Public class TSWTransformControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTransformControls: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?)
```

## Properties

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### mode

```swift title="Declaration"
@objc public var mode: String
```

### space

```swift title="Declaration"
@objc public var space: String
```

### size

```swift title="Declaration"
@objc public var size: Float
```

### translationSnap

```swift title="Declaration"
@objc public var translationSnap: Float
```

### rotationSnap

```swift title="Declaration"
@objc public var rotationSnap: Float
```

### scaleSnap

```swift title="Declaration"
@objc public var scaleSnap: Float
```

### dragging

```swift title="Declaration"
@objc public var dragging: Bool
```

## Methods

### attach

```swift title="Declaration"
@objc(attach:) public func attach(_ object: TSWObject3D)
```

### detach

```swift title="Declaration"
@objc public func detach()
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### getHelper

```swift title="Declaration"
@objc public func getHelper() -> TSWObject3D
```

### pointerDown

```swift title="Declaration"
@objc(pointerDownX:y:button:) public func pointerDown(x: Float, y: Float, button: Int)
```

### pointerMove

```swift title="Declaration"
@objc(pointerMoveX:y:button:) public func pointerMove(x: Float, y: Float, button: Int)
```

### pointerUp

```swift title="Declaration"
@objc(pointerUpButton:) public func pointerUp(button: Int)
```

Defined in `Sources/ThreeObjC/TSWControls.swift` and module `ThreeObjC`.

