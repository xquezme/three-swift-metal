---
title: "DirectionalLightHelper"
sidebar_label: "DirectionalLightHelper"
description: "A helper object to assist with visualizing a DirectionalLight's effect on"
---

```swift title="Declaration"
open class DirectionalLightHelper: Object3D
```

A helper object to assist with visualizing a `DirectionalLight`'s effect on
the scene.

This consists of a plane and a line representing the light's position and
direction. When the directional light or its target are transformed or light
properties change, call `update()`.

```js
const light = new THREE.DirectionalLight( 0xFFFFFF );
scene.add( light );

const helper = new THREE.DirectionalLightHelper( light, 5 );
scene.add( helper );
```

```swift
let light = DirectionalLight(0xFFFFFF)
scene.add(light)

let helper = DirectionalLightHelper(light, 5)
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
    _ light: DirectionalLight,
    _ size: CGFloat = 1,
    _ color: (any MaterialColorConvertible)? = nil,
)
```

Creates a directional light helper for the given light, plane size, and optional color.

## Properties

### light

```swift title="Declaration"
public var light: DirectionalLight
```

The light being visualized.

### color

```swift title="Declaration"
public var color: Color?
```

The color passed in the constructor, or `nil` to use the light's color.

### lightPlane

```swift title="Declaration"
public var lightPlane: Line
```

Contains the line showing the location of the directional light.

### targetLine

```swift title="Declaration"
public var targetLine: Line
```

The target line of the directional light.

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

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

Defined in `Sources/ThreeHelpers/Lights/DirectionalLightHelper.swift` and module `ThreeHelpers`.

