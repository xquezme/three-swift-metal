---
title: "PolarGridHelper"
sidebar_label: "PolarGridHelper"
description: "An object to define polar grids."
---

```swift title="Declaration"
open class PolarGridHelper: LineSegments
```

An object to define polar grids.

```js
const radius = 10;
const sectors = 16;
const rings = 8;
const divisions = 64;

const helper = new THREE.PolarGridHelper( radius, sectors, rings, divisions );
scene.add( helper );
```

```swift
let radius: CGFloat = 10
let sectors: CGFloat = 16
let rings: CGFloat = 8
let divisions: CGFloat = 64

let helper = PolarGridHelper(radius, sectors, rings, divisions)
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
    _ radius: CGFloat,
    _ sectors: CGFloat = 16,
    _ rings: CGFloat = 8,
    _ divisions: CGFloat = 64,
    _ color1: any MaterialColorConvertible = Color(0x444444),
    _ color2: any MaterialColorConvertible = Color(0x888888),
)
```

Creates a polar grid helper with radius, sectors, rings, divisions, and colors.

## Methods

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/PolarGridHelper.swift` and module `ThreeHelpers`.

