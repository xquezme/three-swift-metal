---
title: "LightProbeGridNode"
sidebar_label: "LightProbeGridNode"
description: "A native light-probe grid node wrapper that exposes grid irradiance sampling."
---

```swift title="Declaration"
public final class LightProbeGridNode
```

A native light-probe grid node wrapper that exposes grid irradiance sampling.

## Initializers

### init

```swift title="Declaration"
public init(_ light: LightProbeGrid)
```

Creates a light-probe grid node.

## Properties

### light

```swift title="Declaration"
public let light: LightProbeGrid
```

The light probe grid sampled by this node.

### priority

```swift title="Declaration"
public var priority: Int
```

Selection priority for overlapping grids.

### isLightProbeGridNode

```swift title="Declaration"
public var isLightProbeGridNode: Bool
```

Tests whether this object is a light-probe grid node.

## Methods

### irradiance

```swift title="Declaration"
public func irradiance(position: Node, normal: Node) -> Node
```

Returns the grid irradiance node at a world position and normal.

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridIrradianceNode.swift` and module `ThreeHelpers`.

