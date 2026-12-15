---
title: "DynamicLighting"
sidebar_label: "DynamicLighting"
description: "Dynamic per-scene lighting strategy with configurable light limits."
---

```swift title="Declaration"
public final class DynamicLighting: Lighting
```

Dynamic per-scene lighting strategy with configurable light limits.

```js
const lighting = new DynamicLighting( { maxPointLights: 8 } );
```

```swift
let lighting = DynamicLighting()
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### maxDirectionalLights

```swift title="Declaration"
public var maxDirectionalLights = 8
```

##### maxPointLights

```swift title="Declaration"
public var maxPointLights = 16
```

##### maxSpotLights

```swift title="Declaration"
public var maxSpotLights = 16
```

##### maxHemisphereLights

```swift title="Declaration"
public var maxHemisphereLights = 4
```

## Initializers

### init

```swift title="Declaration"
public init(options: Options = Options())
```

## Properties

### options

```swift title="Declaration"
public var options: Options
```

### nodes

```swift title="Declaration"
public var nodes: [ObjectIdentifier: LightingNode] = [:]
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

Defined in `Sources/ThreeHelpers/Lights/LightingStrategies.swift` and module `ThreeHelpers`.

