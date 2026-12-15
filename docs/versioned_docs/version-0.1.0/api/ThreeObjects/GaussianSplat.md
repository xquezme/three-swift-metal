---
title: "GaussianSplat"
sidebar_label: "GaussianSplat"
description: "A mesh that stores 3D Gaussian splat geometry."
---

```swift title="Declaration"
open class GaussianSplat: Mesh
```

A mesh that stores 3D Gaussian splat geometry.

```js
const splats = new GaussianSplat( geometry );
scene.add( splats );
```

```swift
let splats = GaussianSplat(geometry)
scene.add(splats)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Options for creating a Gaussian splat mesh.

#### Initializers

##### init

```swift title="Declaration"
public init(autoSort: Bool = true)
```

Creates options.

#### Properties

##### autoSort

```swift title="Declaration"
public var autoSort: Bool
```

Whether to sort splats automatically before rendering.

## Initializers

### init

```swift title="Declaration"
public convenience init(_ splatGeometry: BufferGeometry, options: Options = Options())
```

Creates a Gaussian splat mesh from a splat geometry.

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### splatGeometry

```swift title="Declaration"
public var splatGeometry: BufferGeometry
```

The source splat geometry.

### boundingBox

```swift title="Declaration"
public var boundingBox: Box3?
```

The bounding box of the splats, or `nil` until computed.

### boundingSphere

```swift title="Declaration"
public var boundingSphere: Sphere?
```

The bounding sphere of the splats, or `nil` until computed.

### autoSort

```swift title="Declaration"
public var autoSort: Bool
```

Whether splats sort automatically before rendering.

## Methods

### computeBoundingBox

```swift title="Declaration"
public func computeBoundingBox()
```

Computes the bounding box from the stored splat positions.

### computeBoundingSphere

```swift title="Declaration"
public func computeBoundingSphere()
```

Computes the bounding sphere from the stored splat positions.

Defined in `Sources/ThreeObjects/GaussianSplat.swift` and module `ThreeObjects`.

