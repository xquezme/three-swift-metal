---
title: "LightingNode"
sidebar_label: "LightingNode"
description: "A lightweight native node produced by lighting strategies."
---

```swift title="Declaration"
public final class LightingNode
```

A lightweight native node produced by lighting strategies.

## Initializers

### init

```swift title="Declaration"
public init(kind: String, lights: [Object3D] = [])
```

## Properties

### kind

```swift title="Declaration"
public let kind: String
```

### lights

```swift title="Declaration"
public var lights: [Object3D]
```

## Methods

### setLights

```swift title="Declaration"
@discardableResult public func setLights(_ lights: [Object3D]) -> LightingNode
```

Defined in `Sources/ThreeHelpers/Lights/LightingStrategies.swift` and module `ThreeHelpers`.

