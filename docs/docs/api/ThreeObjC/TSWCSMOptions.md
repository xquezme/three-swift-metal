---
title: "TSWCSMOptions"
sidebar_label: "TSWCSMOptions"
description: "Public class TSWCSMOptions in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSMOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCamera:parent:) public init(camera: TSWPerspectiveCamera, parent: TSWObject3D)
```

## Properties

### cascades

```swift title="Declaration"
@objc public var cascades: Int = 3
```

### maxFar

```swift title="Declaration"
@objc public var maxFar: CGFloat = 100000
```

### mode

```swift title="Declaration"
@objc public var mode: String = "practical"
@objc public var shadowMapSize: Int = 2048
```

### shadowBias

```swift title="Declaration"
@objc public var shadowBias: CGFloat = 0.000001
```

### lightDirection

```swift title="Declaration"
@objc public var lightDirection = TSWVector3()
```

### lightIntensity

```swift title="Declaration"
@objc public var lightIntensity: CGFloat = 3
```

### lightNear

```swift title="Declaration"
@objc public var lightNear: CGFloat = 1
```

### lightFar

```swift title="Declaration"
@objc public var lightFar: CGFloat = 2000
```

### lightMargin

```swift title="Declaration"
@objc public var lightMargin: CGFloat = 200
```

Defined in `Sources/ThreeObjC/Helpers/TSWCSM.swift` and module `ThreeObjC`.

