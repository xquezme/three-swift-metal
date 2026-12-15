---
title: "TSWSphere"
sidebar_label: "TSWSphere"
description: "Public class TSWSphere in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSphere: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(center: TSWVector3, radius: Float)
```

## Properties

### center

```swift title="Declaration"
@objc public var center: TSWVector3
```

### radius

```swift title="Declaration"
@objc public var radius: Float
```

## Methods

### containsPoint

```swift title="Declaration"
@objc public func containsPoint(_ point: TSWVector3) -> Bool
```

### distanceToPoint

```swift title="Declaration"
@objc public func distanceToPoint(_ point: TSWVector3) -> Float
```

Defined in `Sources/ThreeObjC/TSWMath.swift` and module `ThreeObjC`.

