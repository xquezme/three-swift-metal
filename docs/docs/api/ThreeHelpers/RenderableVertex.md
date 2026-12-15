---
title: "RenderableVertex"
sidebar_label: "RenderableVertex"
description: "A projected vertex position with world and screen coordinates."
---

```swift title="Declaration"
public final class RenderableVertex
```

A projected vertex position with world and screen coordinates.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### position

```swift title="Declaration"
public var position = Vector3()
```

### positionWorld

```swift title="Declaration"
public var positionWorld = Vector3()
```

### positionScreen

```swift title="Declaration"
public var positionScreen = Vector4()
```

### visible

```swift title="Declaration"
public var visible: Bool = true
```

## Methods

### copy

```swift title="Declaration"
public func copy(_ vertex: RenderableVertex)
```

Copies world and screen positions from another vertex.

Defined in `Sources/ThreeHelpers/Pipeline/ProjectorRenderables.swift` and module `ThreeHelpers`.

