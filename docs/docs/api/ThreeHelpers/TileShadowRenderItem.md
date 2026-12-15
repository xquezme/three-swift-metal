---
title: "TileShadowRenderItem"
sidebar_label: "TileShadowRenderItem"
description: "A render item for one tiled shadow pass."
---

```swift title="Declaration"
public struct TileShadowRenderItem
```

A render item for one tiled shadow pass.

## Properties

### light

```swift title="Declaration"
public let light: DirectionalLight
```

The tile light.

### shadow

```swift title="Declaration"
public let shadow: LightShadow
```

The tile shadow configuration.

### camera

```swift title="Declaration"
public let camera: Camera
```

The tile shadow camera.

### depthLayer

```swift title="Declaration"
public let depthLayer: Int
```

The depth texture layer index.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

