---
title: "CSS3DObject"
sidebar_label: "CSS3DObject"
description: "A 3D object rendered as a native view with Core Animation transformations."
---

```swift title="Declaration"
open class CSS3DObject: Object3D
```

A 3D object rendered as a native view with Core Animation transformations.

```js
const element = new CSS3DObject( div );
```

```swift
let element = CSS3DObject(element: view)
```

## Initializers

### init

```swift title="Declaration"
public init(element: AnyObject? = nil)
```

Creates a CSS3D object wrapping an optional platform view.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty CSS3D object.

## Properties

### isCSS3DObject

```swift title="Declaration"
public let isCSS3DObject = true
```

Whether this object is a CSS3D object.

### element

```swift title="Declaration"
public var element: AnyObject
```

The platform view rendered for this object.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies properties from another CSS3D object.

Defined in `Sources/ThreeHelpers/Pipeline/CSS3DRenderer.swift` and module `ThreeHelpers`.

