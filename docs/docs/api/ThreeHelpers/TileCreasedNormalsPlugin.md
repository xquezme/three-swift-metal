---
title: "TileCreasedNormalsPlugin"
sidebar_label: "TileCreasedNormalsPlugin"
description: "Computes creased vertex normals for scene tile geometries asynchronously."
---

```swift title="Declaration"
public final class TileCreasedNormalsPlugin
```

Computes creased vertex normals for scene tile geometries asynchronously.

```js
tiles.registerPlugin( new TileCreasedNormalsPlugin( { creaseAngle: Math.PI / 6 } ) );
```

```swift
let plugin = TileCreasedNormalsPlugin(creaseAngle: CGFloat.pi / 6)
await plugin.processTileModel(tileModel)
```

## Initializers

### init

```swift title="Declaration"
public init(creaseAngle: CGFloat = CGFloat.pi / 3)
```

Creates a tile normals plugin.

## Properties

### creaseAngle

```swift title="Declaration"
public var creaseAngle: CGFloat
```

The crease angle in radians. Defaults to `pi / 3`.

## Methods

### processTileModel

```swift title="Declaration"
public func processTileModel(_ scene: Object3D) async
```

Computes creased normals for every mesh geometry in the scene.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases resources associated with the plugin.

Defined in `Sources/ThreeHelpers/Pipeline/TileCreasedNormalsPlugin.swift` and module `ThreeHelpers`.

