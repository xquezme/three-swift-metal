---
title: "SunLightNode"
sidebar_label: "SunLightNode"
description: "Light-node bridge for sun lights with cascaded shadow setup."
---

```swift title="Declaration"
public final class SunLightNode
```

Light-node bridge for sun lights with cascaded shadow setup.

```js
const node = new SunLightNode( sunLight );
```

```swift
let node = SunLightNode(light: sunLight)
```

## Initializers

### init

```swift title="Declaration"
public init(light: SunLight? = nil)
```

## Properties

### type

```swift title="Declaration"
public static let type = "SunLightNode"
public let light: SunLight
```

### colorNode

```swift title="Declaration"
public var colorNode: Color
```

### castShadow

```swift title="Declaration"
public var castShadow: Bool
```

## Methods

### setupShadowNode

```swift title="Declaration"
public func setupShadowNode() -> SunShadowNode
```

### setupDirect

```swift title="Declaration"
public func setupDirect() -> (lightDirection: Vector3, lightColor: Color)
```

Defined in `Sources/ThreeHelpers/Lights/SunLightNode.swift` and module `ThreeHelpers`.

