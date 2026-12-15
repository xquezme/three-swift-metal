---
title: "BoxHelper"
sidebar_label: "BoxHelper"
description: "A helper object that graphically shows the world-axis-aligned bounding box"
---

```swift title="Declaration"
open class BoxHelper: LineSegments
```

A helper object that graphically shows the world-axis-aligned bounding box
around an object.

The actual bounding box is handled with `Box3`; this is a visual helper for
debugging. It can be resized with `update()` when the object it was created
from is transformed. The object must have a geometry for this to work, so it
does not work with sprites.

```js
const sphere = new THREE.SphereGeometry();
const object = new THREE.Mesh( sphere, new THREE.MeshBasicMaterial( 0xff0000 ) );
const box = new THREE.BoxHelper( object, 0xffff00 );
scene.add( box );
```

```swift
let sphere = SphereGeometry()
let object = Mesh(sphere, MeshBasicMaterial(parameters: .init(color: 0xff0000)))
let box = BoxHelper(object, 0xffff00)
scene.add(box)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ object: Object3D?,
    _ color: any MaterialColorConvertible = Color(0xffff00),
)
```

Creates a box helper for the given object and color.

## Properties

### object

```swift title="Declaration"
public var object: Object3D?
```

The 3D object being visualized.

## Methods

### update

```swift title="Declaration"
public func update()
```

Updates the helper's geometry to match the dimensions of the object,
including any children.

### setFromObject

```swift title="Declaration"
public func setFromObject(_ object: Object3D) -> Self
```

Updates the wireframe box for the passed object.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/BoxHelper.swift` and module `ThreeHelpers`.

