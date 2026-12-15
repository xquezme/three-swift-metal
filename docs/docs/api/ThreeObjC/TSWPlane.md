---
title: "TSWPlane"
sidebar_label: "TSWPlane"
description: "Public class TSWPlane in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPlane: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(normal: TSWVector3, constant: CGFloat)
```

## Properties

### normal

```swift title="Declaration"
@objc public var normal: TSWVector3
```

### constant

```swift title="Declaration"
@objc public var constant: CGFloat
```

## Methods

### distanceToPoint

```swift title="Declaration"
@objc public func distanceToPoint(_ point: TSWVector3) -> CGFloat
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

