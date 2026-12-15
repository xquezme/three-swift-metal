---
title: "TSWRoundedBoxGeometry"
sidebar_label: "TSWRoundedBoxGeometry"
description: "Public class TSWRoundedBoxGeometry in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRoundedBoxGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(width: CGFloat, height: CGFloat, depth: CGFloat, segments: Int, radius: CGFloat)
```

### init (3)

```swift title="Declaration"
public convenience init(width: CGFloat, height: CGFloat, depth: CGFloat)
```

## Properties

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

### depth

```swift title="Declaration"
@objc public var depth: CGFloat
```

### segments

```swift title="Declaration"
@objc public var segments: Int
```

### radius

```swift title="Declaration"
@objc public var radius: CGFloat
```

## Methods

### fromJSON

```swift title="Declaration"
public static func fromJSON(_ data: [String: Any]) -> TSWRoundedBoxGeometry
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometryFacades.swift` and module `ThreeObjC`.

