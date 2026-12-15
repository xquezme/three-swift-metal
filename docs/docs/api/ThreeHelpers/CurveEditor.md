---
title: "CurveEditor"
sidebar_label: "CurveEditor"
description: "A native model for the tone curve editor."
---

```swift title="Declaration"
public final class CurveEditor
```

A native model for the tone curve editor.

```js
const editor = new CurveEditor( { curves, onChange } );
```

```swift
let editor = CurveEditor(options: CurveEditorOptions(curves: curves))
```

## Initializers

### init

```swift title="Declaration"
public init(options: CurveEditorOptions = CurveEditorOptions())
```

Creates a curve editor model.

## Properties

### curves

```swift title="Declaration"
public var curves: CurveSet
```

The edited curves.

### activeChannel

```swift title="Declaration"
public var activeChannel: String
```

The active channel name: `rgb`, `red`, `green`, or `blue`.

### onChange

```swift title="Declaration"
public var onChange: ((CurveSet) -> Void)?
```

The change callback.

### selectedIndex

```swift title="Declaration"
public var selectedIndex: Int = -1
```

The selected point index, or -1.

### isDragging

```swift title="Declaration"
public var isDragging: Bool = false
```

Whether a point drag is active.

### pointRadius

```swift title="Declaration"
public var pointRadius: Double = 4
```

The point hit radius.

## Methods

### setChannel

```swift title="Declaration"
public func setChannel(_ channelId: String)
```

Selects a channel and clears the selection.

### setCurves

```swift title="Declaration"
public func setCurves(_ curves: CurveSet)
```

Replaces curves with copies and clears the selection.

### getCurves

```swift title="Declaration"
public func getCurves() -> CurveSet
```

Returns copies of all curves.

### getChannelColor

```swift title="Declaration"
public func getChannelColor(_ channelId: String? = nil) -> String
```

Returns the display color for a channel.

### addPoint

```swift title="Declaration"
public func addPoint(x: Double, y: Double) -> Int
```

Adds a point to the active channel and selects it.

### moveSelectedPoint

```swift title="Declaration"
public func moveSelectedPoint(x: Double, y: Double)
```

Moves the selected point. Endpoints move on the Y axis only.

### endDrag

```swift title="Declaration"
public func endDrag()
```

Ends the active drag.

### deleteSelectedPoint

```swift title="Declaration"
public func deleteSelectedPoint()
```

Deletes the selected interior point.

### cancelDrag

```swift title="Declaration"
public func cancelDrag()
```

Restores the curve snapshot captured before the drag.

### notifyChange

```swift title="Declaration"
public func notifyChange()
```

Notifies the change callback with copies of the curves.

### render

```swift title="Declaration"
public func render()
```

Updates the model render state.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

