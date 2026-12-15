---
title: "HemisphereLightHelper"
sidebar_label: "HemisphereLightHelper"
description: "A helper that creates a visual aid consisting of a spherical mesh for a"
---

```swift title="Declaration"
open class HemisphereLightHelper: Object3D
```

A helper that creates a visual aid consisting of a spherical mesh for a
given `HemisphereLight`.

When the hemisphere light is transformed or its light properties change,
call `update()`.

```js
const light = new THREE.HemisphereLight( 0xffffbb, 0x080820, 1 );
const helper = new THREE.HemisphereLightHelper( light, 5 );
scene.add( helper );
```

```swift
let light = HemisphereLight(0xffffbb, 0x080820, 1)
let helper = HemisphereLightHelper(light, 5)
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
    _ light: HemisphereLight,
    _ size: CGFloat = 1,
    _ color: (any MaterialColorConvertible)? = nil,
)
```

Creates a hemisphere light helper for the given light, size, and optional color.

## Properties

### light

```swift title="Declaration"
public var light: HemisphereLight
```

The light being visualized.

### material

```swift title="Declaration"
public var material: MeshBasicMaterial
```

The helper's material.

### color

```swift title="Declaration"
public var color: Color?
```

The color passed in the constructor, or `nil` to use the light's colors.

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

Defined in `Sources/ThreeHelpers/Lights/HemisphereLightHelper.swift` and module `ThreeHelpers`.

