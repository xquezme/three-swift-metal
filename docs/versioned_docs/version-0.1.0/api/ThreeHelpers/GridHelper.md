---
title: "GridHelper"
sidebar_label: "GridHelper"
description: "An object to define two-dimensional grids of lines."
---

```swift title="Declaration"
open class GridHelper: LineSegments
```

An object to define two-dimensional grids of lines.

```js
const size = 10;
const divisions = 10;

const gridHelper = new THREE.GridHelper( size, divisions );
scene.add( gridHelper );
```

```swift
let size: Float = 10
let divisions: Float = 10

let gridHelper = GridHelper(size, divisions)
scene.add(gridHelper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ size: Float,
    _ divisions: Float = 10,
    _ color1: any MaterialColorConvertible = Color(0x444444),
    _ color2: any MaterialColorConvertible = Color(0x888888)
)
```

Creates a grid helper with the given size, divisions, and center and grid line colors.

## Methods

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/GridHelper.swift` and module `ThreeHelpers`.

