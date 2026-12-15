---
title: "TSWInstancedMesh"
sidebar_label: "TSWInstancedMesh"
description: "Public class TSWInstancedMesh in ThreeObjC."
---

```swift title="Declaration"
public final class TSWInstancedMesh: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public init(geometry: TSWGeometry, material: TSWMaterial, count: Int)
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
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

### setPosition

```swift title="Declaration"
@objc(setPositionX:y:z:atIndex:) public func setPosition(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, at index: Int)
```

### setScale

```swift title="Declaration"
@objc(setScaleX:y:z:atIndex:) public func setScale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, at index: Int)
```

### setMatrix

```swift title="Declaration"
@objc(setMatrix:atIndex:) public func setMatrix(_ matrix: TSWMatrix4, at index: Int)
```

### matrix

```swift title="Declaration"
@objc(matrixAt:) public func matrix(at index: Int) -> TSWMatrix4
```

### setColor

```swift title="Declaration"
@objc(setColorHex:atIndex:) public func setColor(_ hex: UInt32, at index: Int)
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjects.swift` and module `ThreeObjC`.

