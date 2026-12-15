---
title: "TSWOrbitControls"
sidebar_label: "TSWOrbitControls"
description: "Public class TSWOrbitControls in ThreeObjC."
---

```swift title="Declaration"
public class TSWOrbitControls: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(controls: OrbitControls)
```

### init (2)

```swift title="Declaration"
public convenience init(object: TSWObject3D, host: TSWControlsHost?)
```

## Properties

### target

```swift title="Declaration"
@objc public var target: TSWVector3
```

### minDistance

```swift title="Declaration"
@objc public var minDistance: CGFloat
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: CGFloat
```

### enableDamping

```swift title="Declaration"
@objc public var enableDamping: Bool
```

### dampingFactor

```swift title="Declaration"
@objc public var dampingFactor: CGFloat
```

### enableZoom

```swift title="Declaration"
@objc public var enableZoom: Bool
```

### enableRotate

```swift title="Declaration"
@objc public var enableRotate: Bool
```

### enablePan

```swift title="Declaration"
@objc public var enablePan: Bool
```

### autoRotate

```swift title="Declaration"
@objc public var autoRotate: Bool
```

### autoRotateSpeed

```swift title="Declaration"
@objc public var autoRotateSpeed: CGFloat
```

### minPolarAngle

```swift title="Declaration"
@objc public var minPolarAngle: CGFloat
```

### maxPolarAngle

```swift title="Declaration"
@objc public var maxPolarAngle: CGFloat
```

### minAzimuthAngle

```swift title="Declaration"
@objc public var minAzimuthAngle: CGFloat
```

### maxAzimuthAngle

```swift title="Declaration"
@objc public var maxAzimuthAngle: CGFloat
```

### zoomToCursor

```swift title="Declaration"
@objc public var zoomToCursor: Bool
```

## Methods

### update

```swift title="Declaration"
@objc public func update() -> Bool
```

### update (2)

```swift title="Declaration"
@objc(updateDeltaTime:) public func update(deltaTime: CGFloat) -> Bool
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### saveState

```swift title="Declaration"
@objc public func saveState()
```

### getPolarAngle

```swift title="Declaration"
@objc public func getPolarAngle() -> CGFloat
```

### getAzimuthalAngle

```swift title="Declaration"
@objc public func getAzimuthalAngle() -> CGFloat
```

### getDistance

```swift title="Declaration"
@objc public func getDistance() -> CGFloat
```

### pan

```swift title="Declaration"
@objc(panDeltaX:deltaY:) public func pan(_ dx: CGFloat, _ dy: CGFloat)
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

### keyDown

```swift title="Declaration"
@objc(keyDownCode:) public func keyDown(code: String)
```

### keyUp

```swift title="Declaration"
@objc(keyUpCode:) public func keyUp(code: String)
```

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

