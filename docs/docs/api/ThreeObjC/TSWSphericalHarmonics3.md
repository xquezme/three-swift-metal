---
title: "TSWSphericalHarmonics3"
sidebar_label: "TSWSphericalHarmonics3"
description: "Public class TSWSphericalHarmonics3 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSphericalHarmonics3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### coefficients

```swift title="Declaration"
@objc public var coefficients: [TSWVector3]
```

## Methods

### setCoefficients

```swift title="Declaration"
@objc(setCoefficients:) public func setCoefficients(_ coefficients: [TSWVector3])
```

### getAt

```swift title="Declaration"
@objc(getAt:target:) public func getAt(_ normal: TSWVector3, target: TSWVector3) -> TSWVector3
```

### getIrradianceAt

```swift title="Declaration"
@objc(getIrradianceAt:target:) public func getIrradianceAt(_ normal: TSWVector3, target: TSWVector3) -> TSWVector3
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ sh: TSWSphericalHarmonics3) -> Bool
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWSphericalHarmonics3
```

### toArray

```swift title="Declaration"
@objc public func toArray() -> [NSNumber]
```

Defined in `Sources/ThreeObjC/Core/TSWMathGeometryTextureFacades.swift` and module `ThreeObjC`.

