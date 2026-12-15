---
title: "Projector"
sidebar_label: "Projector"
description: "A legacy scene projector that flattens visible scene objects into renderable faces, lines, and sprites."
---

```swift title="Declaration"
public final class Projector
```

A legacy scene projector that flattens visible scene objects into renderable faces, lines, and sprites.

```js
const projector = new Projector();
const data = projector.projectScene( scene, camera, true, true );
```

```swift
let projector = Projector()
let data = projector.projectScene(scene, camera, true, true)
```

## Nested Types

### RenderData

```swift title="Declaration"
public struct RenderData
```

The flattened scene projection result.

#### Properties

##### objects

```swift title="Declaration"
public var objects: [RenderableObject] = []
```

##### lights

```swift title="Declaration"
public var lights: [Light] = []
```

##### elements

```swift title="Declaration"
public var elements: [Any] = []
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### projectScene

```swift title="Declaration"
public func projectScene(
    _ scene: Scene,
    _ camera: Camera,
    _ sortObjects: Bool = true,
    _ sortElements: Bool = true,
) -> RenderData
```

Projects visible scene objects for the given camera.

Defined in `Sources/ThreeHelpers/Pipeline/Projector.swift` and module `ThreeHelpers`.

