---
title: "StorageTexture"
sidebar_label: "StorageTexture"
description: "A texture that a compute shader reads or writes."
---

```swift title="Declaration"
public final class StorageTexture: Texture
```

A texture that a compute shader reads or writes.

```js
const storageTexture = new THREE.StorageTexture( 4, 1 );
storageTexture.type = THREE.FloatType;
```

```swift
let storageTexture = StorageTexture(4, 1)
storageTexture.type = FloatType
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int = 1, height: Int = 1)
```

Creates a storage texture with the given dimensions.

### init (2)

```swift title="Declaration"
public convenience init(_ width: Int, _ height: Int = 1)
```

Creates a storage texture with the given dimensions.

### init (3)

```swift title="Declaration"
public required convenience init()
```

Creates a storage texture with default parameters.

## Properties

### texels

```swift title="Declaration"
public var texels: [CGFloat]
```

The tightly packed RGBA float texels backing the CPU reference path.

### storageWidth

```swift title="Declaration"
public var storageWidth: Int
```

The storage width in texels.

### storageHeight

```swift title="Declaration"
public var storageHeight: Int
```

The storage height in texels.

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

Sets the texture size and resets the texel storage.

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

