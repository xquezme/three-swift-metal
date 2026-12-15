---
title: "CSS2DObject"
sidebar_label: "CSS2DObject"
description: "An object rendered as a native platform view by CSS2DRenderer."
---

```swift title="Declaration"
open class CSS2DObject: Object3D
```

An object rendered as a native platform view by `CSS2DRenderer`.

On macOS the element is an `NSView`; on iOS it is a `UIView`. Other
platforms keep the model state without a view-backed element.

```js
const label = new CSS2DObject( element );
```

```swift
let label = CSS2DObject(element: labelView)
```

## Initializers

### init

```swift title="Declaration"
public init(element: AnyObject? = nil)
```

Creates a CSS2D object wrapping an optional platform view.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty CSS2D object.

## Properties

### isCSS2DObject

```swift title="Declaration"
public let isCSS2DObject = true
```

Whether this object is a CSS2D object.

### element

```swift title="Declaration"
public var element: AnyObject
```

The platform view rendered for this object, or a model object on platforms without AppKit or UIKit.

### center

```swift title="Declaration"
public var center: Vector2
```

The anchor point and rotation pivot, expressed in `0...1` normalized view coordinates.

### rotation2D

```swift title="Declaration"
public var rotation2D: CGFloat = 0
```

The counterclockwise rotation in radians.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies properties from another CSS2D object.

Defined in `Sources/ThreeHelpers/Pipeline/CSS2DRenderer.swift` and module `ThreeHelpers`.

