---
title: "ExternalTexture"
sidebar_label: "ExternalTexture"
description: "A texture created externally with the same renderer context."
---

```swift title="Declaration"
open class ExternalTexture: Texture
```

A texture created externally with the same renderer context.

This can be a texture from a protected media stream, device camera feed, or another data feed.

```js
const texture = new THREE.ExternalTexture( sourceTexture );
```

```swift
let texture = ExternalTexture(metalTexture)
```

## Initializers

### init

```swift title="Declaration"
public init(_ sourceTexture: (any MTLTexture)? = nil)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Properties

### sourceTexture

```swift title="Declaration"
public var sourceTexture: (any MTLTexture)?
```

The external Metal texture, if any.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

Defined in `Sources/ThreeTextures/Data/ExternalTexture.swift` and module `ThreeTextures`.

