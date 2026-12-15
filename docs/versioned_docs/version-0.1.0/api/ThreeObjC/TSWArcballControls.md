---
title: "TSWArcballControls"
sidebar_label: "TSWArcballControls"
description: "Public class TSWArcballControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWArcballControls: TSWObjectControls
```

## Initializers

### init

```swift title="Declaration"
public init(camera: TSWPerspectiveCamera, host: TSWControlsHost?, scene: TSWScene?)
```

## Properties

### enableAnimations

```swift title="Declaration"
@objc public var enableAnimations: Bool
```

### enableGrid

```swift title="Declaration"
@objc public var enableGrid: Bool
```

### scaleFactor

```swift title="Declaration"
@objc public var scaleFactor: Float
```

### target

```swift title="Declaration"
@objc public var target: TSWVector3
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

### dispose

```swift title="Declaration"
@objc public func dispose()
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

