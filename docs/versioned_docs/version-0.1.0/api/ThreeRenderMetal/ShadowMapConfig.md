---
title: "ShadowMapConfig"
sidebar_label: "ShadowMapConfig"
description: "Shadow map configuration mirroring the Three.js renderer.shadowMap object."
---

```swift title="Declaration"
public struct ShadowMapConfig: Sendable, Equatable
```

Shadow map configuration mirroring the Three.js `renderer.shadowMap` object.

Shadow maps are disabled by default. Enable them on the renderer, then mark lights with
`castShadow` and meshes with `castShadow` or `receiveShadow` as needed.

```js
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFShadowMap;
renderer.shadowMap.autoUpdate = true;
```

```swift
renderer.shadowMap.enabled = true
renderer.shadowMap.type = .pcf
renderer.shadowMap.autoUpdate = true
```

## Initializers

### init

```swift title="Declaration"
public init(
    enabled: Bool = false,
    type: ShadowMapType = .pcf,
    autoUpdate: Bool = true,
    needsUpdate: Bool = false
)
```

Creates a shadow map configuration.

## Properties

### enabled

```swift title="Declaration"
public var enabled: Bool
```

Whether the renderer renders and samples shadow maps.

### type

```swift title="Declaration"
public var type: ShadowMapType
```

The shadow filtering algorithm used by lit material shaders.

### autoUpdate

```swift title="Declaration"
public var autoUpdate: Bool
```

Whether shadow maps are re-rendered every frame.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Whether shadow maps are re-rendered on the next render call when `autoUpdate` is off.

Defined in `Sources/ThreeRenderMetal/ShadowMapConfig.swift` and module `ThreeRenderMetal`.

