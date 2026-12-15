---
title: "InspectorCanvasTarget"
sidebar_label: "InspectorCanvasTarget"
description: "A canvas target model used by the Viewer tab."
---

```swift title="Declaration"
public final class InspectorCanvasTarget
```

A canvas target model used by the Viewer tab.

```js
const canvasTarget = new CanvasTarget( canvas );
canvasTarget.setSize( 140, 140 );
```

```swift
let canvasTarget = InspectorCanvasTarget()
canvasTarget.setSize(140, 140)
```

## Initializers

### init

```swift title="Declaration"
public init(domElement: InspectorElement = InspectorElement(tag: "canvas", className: ""))
```

Creates a canvas target.

## Properties

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The canvas element.

### width

```swift title="Declaration"
public private(set) var width: Double = 0
```

The canvas width in points.

### height

```swift title="Declaration"
public private(set) var height: Double = 0
```

The canvas height in points.

### pixelRatio

```swift title="Declaration"
public private(set) var pixelRatio: Double = 1
```

The pixel ratio.

### onResize

```swift title="Declaration"
public var onResize: ((Double, Double) -> Void)?
```

A callback invoked when the size changes.

### invalidateHandler

```swift title="Declaration"
public var invalidateHandler: (() -> Void)?
```

A callback invoked when cached backend resources must be released.

### disposeHandler

```swift title="Declaration"
public var disposeHandler: (() -> Void)?
```

A callback invoked on dispose.

## Methods

### setPixelRatio

```swift title="Declaration"
public func setPixelRatio(_ ratio: Double)
```

Sets the pixel ratio.

### setSize

```swift title="Declaration"
public func setSize(_ width: Double, _ height: Double)
```

Sets the canvas size.

### getDrawingBufferSize

```swift title="Declaration"
public func getDrawingBufferSize() -> CGSize
```

Returns the drawing buffer size.

### invalidate

```swift title="Declaration"
public func invalidate()
```

Releases cached backend resources for the target.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the target.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

