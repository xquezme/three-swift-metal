---
title: "SpotLightHelper"
sidebar_label: "SpotLightHelper"
description: "A cone-shaped helper object for visualizing a SpotLight."
---

```swift title="Declaration"
open class SpotLightHelper: Object3D
```

A cone-shaped helper object for visualizing a `SpotLight`.

When the spot light or its target are transformed or light properties
change, call `update()`.

```js
const spotLight = new THREE.SpotLight( 0xffffff );
spotLight.position.set( 10, 10, 10 );
scene.add( spotLight );

const spotLightHelper = new THREE.SpotLightHelper( spotLight );
scene.add( spotLightHelper );
```

```swift
let spotLight = SpotLight(0xffffff)
spotLight.position.set(10, 10, 10)
scene.add(spotLight)

let spotLightHelper = SpotLightHelper(spotLight)
scene.add(spotLightHelper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ light: SpotLight,
    _ color: (any MaterialColorConvertible)? = nil,
)
```

Creates a spot light helper for the given light and optional color.

## Properties

### light

```swift title="Declaration"
public var light: SpotLight
```

The light being visualized.

### color

```swift title="Declaration"
public var color: Color?
```

The color passed in the constructor, or `nil` to use the light's color.

### cone

```swift title="Declaration"
public var cone: LineSegments
```

The cone representing the spot light's range.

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

Updates the helper to match the position and direction of the light.

Defined in `Sources/ThreeHelpers/Lights/SpotLightHelper.swift` and module `ThreeHelpers`.

