---
title: "Box3Helper"
sidebar_label: "Box3Helper"
description: "A helper object to visualize an instance of Box3."
---

```swift title="Declaration"
open class Box3Helper: LineSegments
```

A helper object to visualize an instance of `Box3`.

```js
const box = new THREE.Box3();
box.setFromCenterAndSize( new THREE.Vector3( 1, 1, 1 ), new THREE.Vector3( 2, 1, 3 ) );

const helper = new THREE.Box3Helper( box, 0xffff00 );
scene.add( helper );
```

```swift
var box = Box3()
box.setFromCenterAndSize(Vector3(1, 1, 1), Vector3(2, 1, 3))

let helper = Box3Helper(box, 0xffff00)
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
    _ box: Box3,
    _ color: any MaterialColorConvertible = Color(0xffff00),
)
```

Creates a box helper for the given box and color.

## Properties

### box

```swift title="Declaration"
public var box: Box3
```

The box being visualized.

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

Defined in `Sources/ThreeHelpers/Helpers/Box3Helper.swift` and module `ThreeHelpers`.

