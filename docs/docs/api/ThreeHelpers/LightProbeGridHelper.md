---
title: "LightProbeGridHelper"
sidebar_label: "LightProbeGridHelper"
description: "Visualizes light probe cells as instanced spheres."
---

```swift title="Declaration"
public final class LightProbeGridHelper: InstancedMesh
```

Visualizes light probe cells as instanced spheres.

```js
const helper = new LightProbeGridHelper( grid );
```

```swift
let helper = LightProbeGridHelper(probes: grid)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(probes: LightProbeGrid, sphereSize: CGFloat = 0.12)
```

## Properties

### probes

```swift title="Declaration"
public var probes: LightProbeGrid?
```

## Methods

### update

```swift title="Declaration"
public func update()
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridHelper.swift` and module `ThreeHelpers`.

