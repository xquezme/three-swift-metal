---
title: "TSWSunLightShadow"
sidebar_label: "TSWSunLightShadow"
description: "Public class TSWSunLightShadow in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSunLightShadow: TSWLightShadow
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### cascadeCount

```swift title="Declaration"
@objc public static var cascadeCount: Int
```

### cascadeFade

```swift title="Declaration"
@objc public static var cascadeFade: CGFloat
```

### isSunLightShadow

```swift title="Declaration"
@objc public var isSunLightShadow: Bool
```

### cameras

```swift title="Declaration"
@objc public var cameras: [TSWObject3D]
```

### matrices

```swift title="Declaration"
@objc public var matrices: [TSWMatrix4]
```

### frustums

```swift title="Declaration"
@objc public var frustums: [TSWFrustum]
```

### cascadeSplits

```swift title="Declaration"
@objc public var cascadeSplits: [CGFloat]
```

### cascadeData

```swift title="Declaration"
@objc public var cascadeData: [TSWVector4]
```

### viewports

```swift title="Declaration"
@objc public var viewports: [TSWVector4]
```

## Methods

### getMatrix

```swift title="Declaration"
@objc(matrixAt:) public func getMatrix(_ cascadeIndex: Int) -> TSWMatrix4
```

### getFrustum

```swift title="Declaration"
@objc(frustumAt:) public func getFrustum(_ cascadeIndex: Int) -> TSWFrustum
```

### updateMatrices

```swift title="Declaration"
public func updateMatrices(light: TSWObject3D, viewCamera: TSWObject3D)
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

