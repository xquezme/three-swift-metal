---
title: "TSWMesh"
sidebar_label: "TSWMesh"
description: "An Objective-C compatible mesh."
---

```swift title="Declaration"
public final class TSWMesh: TSWObject3D
```

An Objective-C compatible mesh.

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(geometry: TSWGeometry, material: TSWMaterial)
```

## Properties

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

### materialCount

```swift title="Declaration"
@objc public var materialCount: Int
```

## Methods

### material

```swift title="Declaration"
@objc(materialAt:) public func material(at index: Int) -> TSWMaterial?
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

