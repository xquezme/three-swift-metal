---
title: "LightProbeGrid"
sidebar_label: "LightProbeGrid"
description: "A uniform volumetric grid of light probes."
---

```swift title="Declaration"
public class LightProbeGrid: Light
```

A uniform volumetric grid of light probes.

```js
const grid = new LightProbeGrid( 4, 4, 4 );
```

```swift
let grid = LightProbeGrid(width: 4, height: 4, depth: 4)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(
    width: CGFloat = 1,
    height: CGFloat = 1,
    depth: CGFloat = 1,
    widthProbes: Int? = nil,
    heightProbes: Int? = nil,
    depthProbes: Int? = nil,
)
```

## Properties

### isLightProbeGrid

```swift title="Declaration"
public let isLightProbeGrid = true
```

### width

```swift title="Declaration"
public var width: CGFloat
```

### height

```swift title="Declaration"
public var height: CGFloat
```

### depth

```swift title="Declaration"
public var depth: CGFloat
```

### resolution

```swift title="Declaration"
public var resolution: Vector3
```

### boundingBox

```swift title="Declaration"
public var boundingBox = Box3()
```

### priority

```swift title="Declaration"
public var priority: Int = 0
```

### texture

```swift title="Declaration"
public var texture: Texture?
```

## Methods

### getProbePosition

```swift title="Declaration"
public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int) -> Vector3
```

Returns the world-space center of a probe cell.

### getProbePosition (2)

```swift title="Declaration"
public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int, target: inout Vector3)
```

### updateBoundingBox

```swift title="Declaration"
public func updateBoundingBox()
```

Recomputes the probe grid bounding box.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases generated probe textures.

Defined in `Sources/ThreeHelpers/Lights/LightProbeGrid.swift` and module `ThreeHelpers`.

