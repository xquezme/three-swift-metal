---
title: "PlaneHelper"
sidebar_label: "PlaneHelper"
description: "A helper object to visualize an instance of Plane."
---

```swift title="Declaration"
open class PlaneHelper: Line
```

A helper object to visualize an instance of `Plane`.

```js
const plane = new THREE.Plane( new THREE.Vector3( 1, 1, 0.2 ), 3 );
const helper = new THREE.PlaneHelper( plane, 1, 0xffff00 );
scene.add( helper );
```

```swift
let plane = Plane(Vector3(1, 1, 0.2), 3)
let helper = PlaneHelper(plane, 1, 0xffff00)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ plane: Plane,
    _ size: CGFloat = 1,
    _ hex: any MaterialColorConvertible = Color(0xffff00),
)
```

Creates a plane helper for the given plane, size, and color.

## Properties

### plane

```swift title="Declaration"
public var plane: Plane
```

The plane being visualized.

### size

```swift title="Declaration"
public var size: CGFloat
```

The side length of the plane helper.

## Methods

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/PlaneHelper.swift` and module `ThreeHelpers`.

