---
title: "SelectionBox"
sidebar_label: "SelectionBox"
description: "Selects objects in a scene using a screen-space selection box."
---

```swift title="Declaration"
public final class SelectionBox
```

Selects objects in a scene using a screen-space selection box.

```js
const selectionBox = new SelectionBox( camera, scene );
const selectedObjects = selectionBox.select( startPoint, endPoint );
```

```swift
let selectionBox = SelectionBox(camera, scene)
let selectedObjects = selectionBox.select(startPoint, endPoint)
```

## Initializers

### init

```swift title="Declaration"
public init(_ camera: Camera, _ scene: Scene, deep: CGFloat = .greatestFiniteMagnitude)
```

Creates a selection box for the given camera and scene.

## Properties

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera the scene is rendered with.

### scene

```swift title="Declaration"
public var scene: Scene
```

The scene to search for selected objects.

### startPoint

```swift title="Declaration"
public var startPoint: Vector3
```

The start point of the selection in normalized device coordinates.

### endPoint

```swift title="Declaration"
public var endPoint: Vector3
```

The end point of the selection in normalized device coordinates.

### collection

```swift title="Declaration"
public var collection: [Object3D] = []
```

The selected objects.

### instances

```swift title="Declaration"
public var instances: [String: [Int]] = [:]
```

The selected instance IDs keyed by instanced mesh UUID.

### batches

```swift title="Declaration"
public var batches: [String: [Int]] = [:]
```

The selected batch IDs keyed by batched mesh UUID.

### deep

```swift title="Declaration"
public var deep: CGFloat
```

How far the perspective selection frustum extends.

## Methods

### select

```swift title="Declaration"
public func select(_ startPoint: Vector3? = nil, _ endPoint: Vector3? = nil) -> [Object3D]
```

Selects objects within the box between the start and end points.

Defined in `Sources/ThreeHelpers/Effects/SelectionBox.swift` and module `ThreeHelpers`.

