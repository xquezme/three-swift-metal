---
title: "TSWMarchingCubes"
sidebar_label: "TSWMarchingCubes"
description: "Public class TSWMarchingCubes in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMarchingCubes: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithResolution:material:) public init(resolution: Int, material: TSWMaterial)
```

## Properties

### isMarchingCubes

```swift title="Declaration"
@objc public var isMarchingCubes: Bool
```

### isolation

```swift title="Declaration"
@objc public var isolation: CGFloat
```

### enableUvs

```swift title="Declaration"
@objc public var enableUvs: Bool
```

### enableColors

```swift title="Declaration"
@objc public var enableColors: Bool
```

## Methods

### initField

```swift title="Declaration"
@objc(initFieldWithResolution:) public func initField(_ resolution: Int)
```

### addBall

```swift title="Declaration"
@objc(addBallX:y:z:strength:subtract:color:) public func addBall(
    ballx: CGFloat,
    bally: CGFloat,
    ballz: CGFloat,
    strength: CGFloat,
    subtract: CGFloat,
    color: TSWColor?,
)
```

### addPlaneX

```swift title="Declaration"
@objc(addPlaneXWithStrength:subtract:) public func addPlaneX(strength: CGFloat, subtract: CGFloat)
```

### addPlaneY

```swift title="Declaration"
@objc(addPlaneYWithStrength:subtract:) public func addPlaneY(strength: CGFloat, subtract: CGFloat)
```

### addPlaneZ

```swift title="Declaration"
@objc(addPlaneZWithStrength:subtract:) public func addPlaneZ(strength: CGFloat, subtract: CGFloat)
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### update

```swift title="Declaration"
@objc public func update()
```

Defined in `Sources/ThreeObjC/Geometry/TSWMarchingCubes.swift` and module `ThreeObjC`.

