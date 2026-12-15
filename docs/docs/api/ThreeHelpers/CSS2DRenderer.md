---
title: "CSS2DRenderer"
sidebar_label: "CSS2DRenderer"
description: "Renders CSS2DObject views by projecting world positions to screen space."
---

```swift title="Declaration"
public final class CSS2DRenderer
```

Renders `CSS2DObject` views by projecting world positions to screen space.

```js
const labelRenderer = new CSS2DRenderer();
labelRenderer.setSize( window.innerWidth, window.innerHeight );
labelRenderer.render( scene, camera );
```

```swift
let labelRenderer = CSS2DRenderer()
labelRenderer.setSize(width: 512, height: 512)
labelRenderer.render(scene, camera)
```

## Initializers

### init

```swift title="Declaration"
public init(element: AnyObject? = nil)
```

Creates a CSS2D renderer with an optional host view.

## Properties

### domElement

```swift title="Declaration"
public let domElement: AnyObject
```

The root platform view that hosts projected elements.

### sortObjects

```swift title="Declaration"
public var sortObjects = true
```

Whether elements receive ordering based on render order and camera distance.

## Methods

### getSize

```swift title="Declaration"
public func getSize() -> (width: CGFloat, height: CGFloat)
```

Returns the current renderer size.

### setSize

```swift title="Declaration"
public func setSize(width: CGFloat, height: CGFloat)
```

Resizes the renderer and its host view.

### render

```swift title="Declaration"
public func render(_ scene: Object3D, _ camera: Camera)
```

Projects and places all CSS2D objects in the scene graph.

Defined in `Sources/ThreeHelpers/Pipeline/CSS2DRenderer.swift` and module `ThreeHelpers`.

