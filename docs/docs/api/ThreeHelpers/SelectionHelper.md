---
title: "SelectionHelper"
sidebar_label: "SelectionHelper"
description: "Tracks a rectangular selection gesture over a renderer viewport."
---

```swift title="Declaration"
public final class SelectionHelper
```

Tracks a rectangular selection gesture over a renderer viewport.

```js
const helper = new SelectionHelper( renderer, 'selectBox' );
```

```swift
let helper = SelectionHelper(renderer: renderer)
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, cssClassName: String = "selectBox")
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### cssClassName

```swift title="Declaration"
public let cssClassName: String
```

### isDown

```swift title="Declaration"
public var isDown = false
```

### enabled

```swift title="Declaration"
public var enabled = true
```

### startPoint

```swift title="Declaration"
public var startPoint = Vector2()
```

### pointTopLeft

```swift title="Declaration"
public var pointTopLeft = Vector2()
```

### pointBottomRight

```swift title="Declaration"
public var pointBottomRight = Vector2()
```

## Methods

### onSelectStart

```swift title="Declaration"
public func onSelectStart(_ x: CGFloat, _ y: CGFloat)
```

Begins a selection gesture at normalized or pixel coordinates.

### onSelectMove

```swift title="Declaration"
public func onSelectMove(_ x: CGFloat, _ y: CGFloat)
```

Updates the selection rectangle end point.

### onSelectEnd

```swift title="Declaration"
public func onSelectEnd()
```

Finishes the current selection gesture.

### selectionRect

```swift title="Declaration"
public func selectionRect() -> Vector4
```

Returns the current rectangle as `(x, y, width, height)`.

### dispose

```swift title="Declaration"
public func dispose()
```

Stops tracking gestures and clears selection state.

Defined in `Sources/ThreeHelpers/Effects/SelectionHelper.swift` and module `ThreeHelpers`.

