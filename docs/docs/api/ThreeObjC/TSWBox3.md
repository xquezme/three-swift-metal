---
title: "TSWBox3"
sidebar_label: "TSWBox3"
description: "Public class TSWBox3 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBox3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(min: TSWVector3, max: TSWVector3)
```

## Properties

### min

```swift title="Declaration"
@objc public var min: TSWVector3
```

### max

```swift title="Declaration"
@objc public var max: TSWVector3
```

## Methods

### containsPoint

```swift title="Declaration"
@objc public func containsPoint(_ point: TSWVector3) -> Bool
```

### getSize

```swift title="Declaration"
@objc public func getSize() -> TSWVector3
```

### intersect

```swift title="Declaration"
@objc public func intersect(_ other: TSWBox3) -> TSWBox3
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

