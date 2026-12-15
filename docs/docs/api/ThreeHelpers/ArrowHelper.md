---
title: "ArrowHelper"
sidebar_label: "ArrowHelper"
description: "A 3D arrow object for visualizing directions."
---

```swift title="Declaration"
open class ArrowHelper: Object3D
```

A 3D arrow object for visualizing directions.

```js
const dir = new THREE.Vector3( 1, 2, 0 );

// normalize the direction vector (convert to vector of length 1)
dir.normalize();

const origin = new THREE.Vector3( 0, 0, 0 );
const length = 1;
const hex = 0xffff00;

const arrowHelper = new THREE.ArrowHelper( dir, origin, length, hex );
scene.add( arrowHelper );
```

```swift
var dir = Vector3(1, 2, 0)

// normalize the direction vector (convert to vector of length 1)
dir.normalize()

let origin = Vector3(0, 0, 0)
let length: CGFloat = 1
let hex = 0xffff00

let arrowHelper = ArrowHelper(dir, origin, length, hex)
scene.add(arrowHelper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ dir: Vector3,
    _ origin: Vector3 = Vector3(0, 0, 0),
    _ length: CGFloat = 1,
    _ color: any MaterialColorConvertible = Color(0xffff00),
    _ headLength: CGFloat? = nil,
    _ headWidth: CGFloat? = nil,
)
```

Creates an arrow helper with the given direction, origin, length, color, and head dimensions.

## Properties

### line

```swift title="Declaration"
public var line: Line
```

The line part of the arrow helper.

### cone

```swift title="Declaration"
public var cone: Mesh
```

The cone part of the arrow helper.

## Methods

### setDirection

```swift title="Declaration"
public func setDirection(_ dir: Vector3)
```

Sets the direction of the helper from a normalized direction vector.

### setLength

```swift title="Declaration"
public func setLength(
    _ length: CGFloat,
    _ headLength: CGFloat? = nil,
    _ headWidth: CGFloat? = nil,
)
```

Sets the length of the helper and its head dimensions.

### setColor

```swift title="Declaration"
public func setColor(_ color: any MaterialColorConvertible)
```

Sets the color of the helper.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/ArrowHelper.swift` and module `ThreeHelpers`.

