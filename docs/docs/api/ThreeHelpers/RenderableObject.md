---
title: "RenderableObject"
sidebar_label: "RenderableObject"
description: "A projected object entry used by the legacy projector."
---

```swift title="Declaration"
public final class RenderableObject
```

A projected object entry used by the legacy projector.

```js
const renderable = new RenderableObject();
```

```swift
let renderable = RenderableObject()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### id

```swift title="Declaration"
public var id: Int = 0
```

### object

```swift title="Declaration"
public var object: Object3D?
```

### projection

```swift title="Declaration"
public var projection: String = ""
public var z: CGFloat = 0
```

### renderOrder

```swift title="Declaration"
public var renderOrder: Int = 0
```

Defined in `Sources/ThreeHelpers/Pipeline/ProjectorRenderables.swift` and module `ThreeHelpers`.

