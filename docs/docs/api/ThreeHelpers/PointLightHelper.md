---
title: "PointLightHelper"
sidebar_label: "PointLightHelper"
description: "A helper object consisting of a spherical mesh for visualizing a PointLight."
---

```swift title="Declaration"
open class PointLightHelper: Mesh
```

A helper object consisting of a spherical mesh for visualizing a `PointLight`.

```js
const pointLight = new THREE.PointLight( 0xff0000, 1, 100 );
pointLight.position.set( 10, 10, 10 );
scene.add( pointLight );

const sphereSize = 1;
const pointLightHelper = new THREE.PointLightHelper( pointLight, sphereSize );
scene.add( pointLightHelper );
```

```swift
let pointLight = PointLight(0xff0000, 1, 100)
pointLight.position.set(10, 10, 10)
scene.add(pointLight)

let sphereSize: CGFloat = 1
let pointLightHelper = PointLightHelper(pointLight, sphereSize)
scene.add(pointLightHelper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ light: PointLight,
    _ sphereSize: CGFloat = 1,
    _ color: (any MaterialColorConvertible)? = nil,
)
```

Creates a point light helper for the given light, sphere size, and optional color.

## Properties

### light

```swift title="Declaration"
public var light: PointLight
```

The light being visualized.

### color

```swift title="Declaration"
public var color: Color?
```

The color passed in the constructor, or `nil` to use the light's color.

## Methods

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

### update

```swift title="Declaration"
public func update()
```

Updates the helper to match the position of the light.

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

Defined in `Sources/ThreeHelpers/Lights/PointLightHelper.swift` and module `ThreeHelpers`.

