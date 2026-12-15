---
title: "InteractionManager"
sidebar_label: "InteractionManager"
description: "Projects registered object transforms into viewport matrices for HTML overlay alignment."
---

```swift title="Declaration"
public final class InteractionManager
```

Projects registered object transforms into viewport matrices for HTML overlay alignment.

```js
const interactions = new InteractionManager();
interactions.connect( renderer, camera );
interactions.add( mesh );
interactions.update();
```

```swift
let interactions = InteractionManager()
interactions.connect(renderer: renderer, camera: camera)
interactions.add(mesh)
interactions.update()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### objects

```swift title="Declaration"
public var objects: [Object3D] = []
```

### camera

```swift title="Declaration"
public var camera: Camera?
```

### renderer

```swift title="Declaration"
public var renderer: MetalRenderer?
```

### viewportSize

```swift title="Declaration"
public var viewportSize = Vector2(1, 1)
```

### transforms

```swift title="Declaration"
public private(set) var transforms: [ObjectIdentifier: Matrix4] = [:]
```

## Methods

### add

```swift title="Declaration"
public func add(_ objects: Object3D...) -> InteractionManager
```

### remove

```swift title="Declaration"
public func remove(_ objects: Object3D...) -> InteractionManager
```

### connect

```swift title="Declaration"
public func connect(renderer: MetalRenderer, camera: Camera)
```

### update

```swift title="Declaration"
public func update()
```

Computes viewport-projected matrices for registered objects.

### disconnect

```swift title="Declaration"
public func disconnect()
```

Clears registered renderer/camera references and cached transforms.

Defined in `Sources/ThreeHelpers/Geometry/InteractionManager.swift` and module `ThreeHelpers`.

