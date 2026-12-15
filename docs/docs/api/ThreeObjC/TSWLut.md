---
title: "TSWLut"
sidebar_label: "TSWLut"
description: "Public class TSWLut in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLut: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithColorMap:count:) public init(colorMap: String, count: Int)
```

## Properties

### n

```swift title="Declaration"
@objc public var n: Int
```

### minV

```swift title="Declaration"
@objc public var minV: CGFloat
```

### maxV

```swift title="Declaration"
@objc public var maxV: CGFloat
```

### mapCount

```swift title="Declaration"
@objc public var mapCount: Int
```

## Methods

### getColor

```swift title="Declaration"
@objc(colorForAlpha:) public func getColor(_ alpha: CGFloat) -> TSWColor
```

Defined in `Sources/ThreeObjC/Core/TSWMathGeometryTextureFacades.swift` and module `ThreeObjC`.

