---
title: "LightProbeGridWebGL"
sidebar_label: "LightProbeGridWebGL"
description: "A volumetric grid of L2 spherical-harmonic irradiance probes."
---

```swift title="Declaration"
public final class LightProbeGridWebGL: LightProbeGrid
```

A volumetric grid of L2 spherical-harmonic irradiance probes.

```js
const grid = new LightProbeGridWebGL( 4, 4, 4 );
await grid.bake( renderer, scene );
```

```swift
let grid = LightProbeGridWebGL(width: 4, height: 4, depth: 4)
try grid.bake(renderer: renderer, scene: scene)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public override init(
    width: CGFloat = 1,
    height: CGFloat = 1,
    depth: CGFloat = 1,
    widthProbes: Int? = nil,
    heightProbes: Int? = nil,
    depthProbes: Int? = nil,
)
```

## Properties

### atlasPadding

```swift title="Declaration"
public static let atlasPadding = 1
```

### atlasSubVolumes

```swift title="Declaration"
public static let atlasSubVolumes = 7
```

## Methods

### bake

```swift title="Declaration"
public func bake(
    renderer: MetalRenderer,
    scene: Scene,
    options: [String: Any] = [:],
) throws -> LightProbeGridWebGL
```

Bakes probes by rendering cubemaps at probe positions and projecting them to L2 SH.

Options accepts `cubemapSize`, `near`, `far`, `bounces`, `start`, `count`, and `pass`.

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridWebGL.swift` and module `ThreeHelpers`.

