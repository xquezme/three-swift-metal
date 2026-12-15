---
title: "RenderableFace"
sidebar_label: "RenderableFace"
description: "A projected triangle face."
---

```swift title="Declaration"
public final class RenderableFace
```

A projected triangle face.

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

### v1

```swift title="Declaration"
public var v1 = RenderableVertex()
```

### v2

```swift title="Declaration"
public var v2 = RenderableVertex()
```

### v3

```swift title="Declaration"
public var v3 = RenderableVertex()
```

### color

```swift title="Declaration"
public var color = Color()
```

### color2

```swift title="Declaration"
public var color2 = Color()
```

### color3

```swift title="Declaration"
public var color3 = Color()
```

### vertexNormalsModel

```swift title="Declaration"
public var vertexNormalsModel = [Vector3(), Vector3(), Vector3()]
```

### vertexNormalsLength

```swift title="Declaration"
public var vertexNormalsLength: Int = 0
```

### normalModel

```swift title="Declaration"
public var normalModel = Vector3()
```

### material

```swift title="Declaration"
public var material: Material?
```

### uvs

```swift title="Declaration"
public var uvs = [Vector2(), Vector2(), Vector2()]
```

### z

```swift title="Declaration"
public var z: CGFloat = 0
```

### renderOrder

```swift title="Declaration"
public var renderOrder: Int = 0
```

Defined in `Sources/ThreeHelpers/Pipeline/ProjectorRenderables.swift` and module `ThreeHelpers`.

