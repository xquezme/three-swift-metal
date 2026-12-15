---
title: "RenderableLine"
sidebar_label: "RenderableLine"
description: "A projected line segment."
---

```swift title="Declaration"
public final class RenderableLine
```

A projected line segment.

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

### vertexColors

```swift title="Declaration"
public var vertexColors = [Color(), Color()]
```

### material

```swift title="Declaration"
public var material: Material?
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

