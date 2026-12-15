---
title: "TSWGaussianSplat"
sidebar_label: "TSWGaussianSplat"
description: "Public class TSWGaussianSplat in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGaussianSplat: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(geometry: TSWGeometry)
```

### init (3)

```swift title="Declaration"
public init(geometry: TSWGeometry, autoSort: Bool)
```

## Properties

### splatGeometry

```swift title="Declaration"
@objc public var splatGeometry: TSWGeometry
```

### boundingBox

```swift title="Declaration"
@objc public var boundingBox: TSWBox3?
```

### boundingSphere

```swift title="Declaration"
@objc public var boundingSphere: TSWSphere?
```

### autoSort

```swift title="Declaration"
@objc public var autoSort: Bool
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

## Methods

### computeBoundingBox

```swift title="Declaration"
@objc public func computeBoundingBox()
```

### computeBoundingSphere

```swift title="Declaration"
@objc public func computeBoundingSphere()
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

