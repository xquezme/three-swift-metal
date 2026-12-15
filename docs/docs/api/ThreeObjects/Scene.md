---
title: "Scene"
sidebar_label: "Scene"
description: "A scene that defines what is rendered and where."
---

```swift title="Declaration"
open class Scene: Object3D
```

A scene that defines what is rendered and where.

```js
const scene = new THREE.Scene();
scene.background = new THREE.Color( 0x000000 );
scene.add( mesh );
```

```swift
let scene = Scene()
scene.background = Color(0x000000)
scene.add(mesh)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### background

```swift title="Declaration"
public var background: (any SceneBackground)?
```

The scene background: a color or a texture.

### environment

```swift title="Declaration"
public var environment: Texture?
```

The environment map applied to physical materials in the scene.

### fog

```swift title="Declaration"
public var fog: (any SceneFog)?
```

The fog affecting objects rendered in the scene.

### backgroundBlurriness

```swift title="Declaration"
public var backgroundBlurriness: CGFloat = 0
```

The blurriness of the background environment map.

### backgroundIntensity

```swift title="Declaration"
public var backgroundIntensity: CGFloat = 1
```

The intensity multiplier for the background.

### backgroundRotation

```swift title="Declaration"
public var backgroundRotation: Euler = Euler()
```

The rotation of the background in radians.

### environmentIntensity

```swift title="Declaration"
public var environmentIntensity: CGFloat = 1
```

The intensity multiplier for the environment map.

### environmentRotation

```swift title="Declaration"
public var environmentRotation: Euler = Euler()
```

The rotation of the environment map in radians.

### overrideMaterial

```swift title="Declaration"
public var overrideMaterial: Material?
```

A material that overrides all materials in the scene.

### autoUpdate

```swift title="Declaration"
public var autoUpdate: Bool = true
```

Whether the renderer updates the scene automatically.

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Defined in `Sources/ThreeObjects/Scene/Scene.swift` and module `ThreeObjects`.

