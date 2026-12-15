---
title: "VXGITexture3D"
sidebar_label: "VXGITexture3D"
description: "A CPU 3D texture with a full float mip chain and trilinear sampling."
---

```swift title="Declaration"
public final class VXGITexture3D
```

A CPU 3D texture with a full float mip chain and trilinear sampling.

The texture mirrors the `Storage3DTexture` resources of the voxel volume.
It uses clamp-to-edge wrapping and blends adjacent mip levels by the level value.

```js
const value = opacityNode.sample( uvw ).level( lod );
```

```swift
let value = opacityNode.sample(uvw, level: lod)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty 1x1x1 texture.

## Properties

### name

```swift title="Declaration"
public var name: String = ""
```

The resource name.

### width

```swift title="Declaration"
public var width: Int
```

The width of the finest level.

### height

```swift title="Declaration"
public var height: Int
```

The height of the finest level.

### depth

```swift title="Declaration"
public var depth: Int
```

The depth of the finest level.

### levelCount

```swift title="Declaration"
public var levelCount: Int
```

The number of mip levels.

## Methods

### load

```swift title="Declaration"
public func load(_ x: Int, _ y: Int, _ z: Int, level: Int = 0) -> Vector4
```

Returns one texel of the given mip level.

### sample

```swift title="Declaration"
public func sample(_ uvw: Vector3, level: CGFloat = 0) -> Vector4
```

Samples the texture at normalized coordinates and a fractional mip level.

### sample (2)

```swift title="Declaration"
public func sample(_ uvw: Vector3) -> Vector4
```

Samples the texture at normalized coordinates with a default level.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

