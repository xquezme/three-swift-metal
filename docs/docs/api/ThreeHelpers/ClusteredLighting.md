---
title: "ClusteredLighting"
sidebar_label: "ClusteredLighting"
description: "Tiled/clustered lighting strategy."
---

```swift title="Declaration"
public final class ClusteredLighting: Lighting
```

Tiled/clustered lighting strategy.

```js
const lighting = new ClusteredLighting( 1024, 32, 24, 64 );
```

```swift
let lighting = ClusteredLighting()
```

## Initializers

### init

```swift title="Declaration"
public init(maxLights: Int = 1024, tileSize: Int = 32, zSlices: Int = 24, maxLightsPerCluster: Int = 64)
```

## Properties

### maxLights

```swift title="Declaration"
public var maxLights: Int
```

### tileSize

```swift title="Declaration"
public var tileSize: Int
```

### zSlices

```swift title="Declaration"
public var zSlices: Int
```

### maxLightsPerCluster

```swift title="Declaration"
public var maxLightsPerCluster: Int
```

## Methods

### createNode

```swift title="Declaration"
public override func createNode(_ lights: [Object3D] = []) -> LightingNode
```

### getNode

```swift title="Declaration"
public override func getNode(_ scene: Object3D) -> LightingNode?
```

### beginRender

```swift title="Declaration"
public override func beginRender(_ scene: Object3D)
```

### finishRender

```swift title="Declaration"
public override func finishRender(_ scene: Object3D)
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/LightingStrategies.swift` and module `ThreeHelpers`.

