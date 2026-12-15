---
title: "RectAreaLightHelper"
sidebar_label: "RectAreaLightHelper"
description: "A helper object to visualize a RectAreaLight."
---

```swift title="Declaration"
open class RectAreaLightHelper: Line
```

A helper object to visualize a `RectAreaLight`.

```js
const light = new THREE.RectAreaLight( 0xffffff, 5, 4, 2 );
const helper = new RectAreaLightHelper( light );
scene.add( helper );
```

```swift
let light = RectAreaLight(0xffffff, 5, 4, 2)
let helper = RectAreaLightHelper(light)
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
    _ light: RectAreaLight,
    _ color: (any MaterialColorConvertible)? = nil,
)
```

## Properties

### light

```swift title="Declaration"
public var light: RectAreaLight
```

The light being visualized.

### color

```swift title="Declaration"
public var color: Color?
```

An optional explicit helper color.

## Methods

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/RectAreaLightHelper.swift` and module `ThreeHelpers`.

