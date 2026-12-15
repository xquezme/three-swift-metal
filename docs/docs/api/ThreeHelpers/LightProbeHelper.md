---
title: "LightProbeHelper"
sidebar_label: "LightProbeHelper"
description: "Renders a sphere that visualizes the irradiance of a light probe."
---

```swift title="Declaration"
public final class LightProbeHelper: Mesh
```

Renders a sphere that visualizes the irradiance of a light probe.

```js
const helper = new LightProbeHelper( lightProbe );
scene.add( helper );
```

```swift
let helper = LightProbeHelper(lightProbe)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public init(_ lightProbe: LightProbe, size: CGFloat = 1)
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### lightProbe

```swift title="Declaration"
public let lightProbe: LightProbe
```

### size

```swift title="Declaration"
public var size: CGFloat
```

## Methods

### onBeforeRender

```swift title="Declaration"
public func onBeforeRender()
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Lights/LightProbeHelper.swift` and module `ThreeHelpers`.

