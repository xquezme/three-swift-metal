---
title: "Lighting"
sidebar_label: "Lighting"
description: "Base class for scene lighting strategies."
---

```swift title="Declaration"
open class Lighting
```

Base class for scene lighting strategies.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### createNode

```swift title="Declaration"
open func createNode(_ lights: [Object3D] = []) -> LightingNode
```

### getNode

```swift title="Declaration"
open func getNode(_ scene: Object3D) -> LightingNode?
```

### beginRender

```swift title="Declaration"
open func beginRender(_ scene: Object3D)
```

### finishRender

```swift title="Declaration"
open func finishRender(_ scene: Object3D)
```

### dispose

```swift title="Declaration"
open func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/LightingStrategies.swift` and module `ThreeHelpers`.

