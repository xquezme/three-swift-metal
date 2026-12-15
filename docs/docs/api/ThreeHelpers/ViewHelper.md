---
title: "ViewHelper"
sidebar_label: "ViewHelper"
description: "A small orientation gizmo showing the X, Y, and Z axes."
---

```swift title="Declaration"
public final class ViewHelper: Scene
```

A small orientation gizmo showing the X, Y, and Z axes.

```js
const viewHelper = new ViewHelper( camera, renderer.domElement );
viewHelper.render( renderer );
```

```swift
let viewHelper = ViewHelper(camera: camera)
viewHelper.render(renderer: renderer)
```

## Nested Types

### Location

```swift title="Declaration"
public struct Location: Sendable
```

Viewport placement for the helper.

#### Properties

##### top

```swift title="Declaration"
public var top: CGFloat?
```

##### right

```swift title="Declaration"
public var right: CGFloat = 0
```

##### bottom

```swift title="Declaration"
public var bottom: CGFloat = 0
```

##### left

```swift title="Declaration"
public var left: CGFloat?
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(camera: Camera)
```

Creates a view helper for the given camera.

## Properties

### isViewHelper

```swift title="Declaration"
public let isViewHelper: Bool = true
```

Whether this object is a view helper.

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera controlled by the helper.

### animating

```swift title="Declaration"
public var animating: Bool = false
```

Whether the camera is animating toward a chosen axis.

### center

```swift title="Declaration"
public var center = Vector3()
```

The orbit center.

### location

```swift title="Declaration"
public var location = Location()
```

The helper viewport location.

### labelFont

```swift title="Declaration"
public var labelFont: String = "Arial"
/// The label color.
```

The label font name.

### labelColor

```swift title="Declaration"
public var labelColor = Color(0xffffff)
```

### labelRadius

```swift title="Declaration"
public var labelRadius: CGFloat = 14
```

The label radius.

## Methods

### render

```swift title="Declaration"
public func render(renderer: MetalRenderer)
```

Renders the helper using the orthographic helper camera.

### handleClick

```swift title="Declaration"
public func handleClick(_ x: CGFloat, _ y: CGFloat) -> Bool
```

Handles a click in normalized helper coordinates and selects an axis.

### update

```swift title="Declaration"
public func update(delta: CGFloat)
```

Advances the camera animation.

### setLabels

```swift title="Declaration"
public func setLabels(_ labelX: String, _ labelY: String, _ labelZ: String)
```

Updates the axis label strings.

### setLabelStyle

```swift title="Declaration"
public func setLabelStyle(font: String, color: Color, radius: CGFloat)
```

Updates the label style.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases helper geometry, materials, and label textures.

Defined in `Sources/ThreeHelpers/Effects/ViewHelper.swift` and module `ThreeHelpers`.

