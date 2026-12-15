---
title: "GroundedSkybox"
sidebar_label: "GroundedSkybox"
description: "A ground-projected skybox."
---

```swift title="Declaration"
public final class GroundedSkybox: Mesh
```

A ground-projected skybox.

```js
const skybox = new GroundedSkybox( envMap, 15, 100 );
skybox.position.y = 15;
```

```swift
let skybox = try GroundedSkybox(map: environmentMap, height: 15, radius: 100)
skybox.position.y = 15
```

## Initializers

### init

```swift title="Declaration"
public init(map: Texture, height: CGFloat, radius: CGFloat, resolution: Int = 128) throws
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### height

```swift title="Declaration"
public let height: CGFloat
```

### radius

```swift title="Declaration"
public let radius: CGFloat
```

### resolution

```swift title="Declaration"
public let resolution: Int
```

Defined in `Sources/ThreeHelpers/Lights/GroundedSkybox.swift` and module `ThreeHelpers`.

