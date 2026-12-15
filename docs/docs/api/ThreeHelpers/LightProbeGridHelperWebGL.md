---
title: "LightProbeGridHelperWebGL"
sidebar_label: "LightProbeGridHelperWebGL"
description: "Visualizes a light-probe grid with spheres shaded by L2 spherical harmonics."
---

```swift title="Declaration"
public final class LightProbeGridHelperWebGL: InstancedMesh
```

Visualizes a light-probe grid with spheres shaded by L2 spherical harmonics.

Native Swift equivalent of the WebGL helper: it uses the same instanced
geometry, probe position mapping, atlas UVW mapping, and SH shader.

```js
const helper = new LightProbeGridHelperWebGL( probes );
```

```swift
let helper = LightProbeGridHelperWebGL(probes: grid)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates an empty probe grid helper.

### init (2)

```swift title="Declaration"
public init(probes: LightProbeGrid, sphereSize: CGFloat = 0.12)
```

Creates a helper visualizing the given probe grid.

## Properties

### probes

```swift title="Declaration"
public var probes: LightProbeGrid
```

The visualized probe grid.

## Methods

### update

```swift title="Declaration"
public func update()
```

Rebuilds instance matrices, UVW attributes, and shader uniforms.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases geometry and material resources.

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridHelperWebGL.swift` and module `ThreeHelpers`.

