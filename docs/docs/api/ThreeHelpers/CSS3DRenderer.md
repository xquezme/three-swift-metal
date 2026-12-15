---
title: "CSS3DRenderer"
sidebar_label: "CSS3DRenderer"
description: "Renders CSS3DObject and CSS3DSprite views with a native view hierarchy"
---

```swift title="Declaration"
public final class CSS3DRenderer
```

Renders `CSS3DObject` and `CSS3DSprite` views with a native view hierarchy
driven by camera projection and Core Animation 3D transforms.

```js
const renderer = new CSS3DRenderer();
renderer.setSize( window.innerWidth, window.innerHeight );
renderer.render( scene, camera );
```

```swift
let renderer = CSS3DRenderer()
renderer.setSize(width: 512, height: 512)
renderer.render(scene, camera)
```

## Initializers

### init

```swift title="Declaration"
public init(element: AnyObject? = nil)
```

Creates a CSS3D renderer with an optional host view.

## Properties

### domElement

```swift title="Declaration"
public let domElement: AnyObject
```

The root platform view hosting the projected elements.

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

Resizes the renderer host and camera views.

### render

```swift title="Declaration"
public func render(_ scene: Object3D, _ camera: Camera)
```

Renders every visible CSS3D object with camera projection and world transforms.

Defined in `Sources/ThreeHelpers/Pipeline/CSS3DRenderer.swift` and module `ThreeHelpers`.

