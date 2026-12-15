---
title: "TSWDragControls"
sidebar_label: "TSWDragControls"
description: "Public class TSWDragControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWDragControls: TSWObjectControls
```

## Initializers

### init

```swift title="Declaration"
public init(objects: [TSWObject3D], camera: TSWPerspectiveCamera, host: TSWControlsHost?)
```

## Properties

### recursive

```swift title="Declaration"
@objc public var recursive: Bool
```

### transformGroup

```swift title="Declaration"
@objc public var transformGroup: Bool
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

## Methods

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

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

