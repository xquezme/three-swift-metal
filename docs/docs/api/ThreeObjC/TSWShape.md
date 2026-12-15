---
title: "TSWShape"
sidebar_label: "TSWShape"
description: "Public class TSWShape in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShape: TSWPath
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(points: [TSWVector2])
```

## Properties

### holeCount

```swift title="Declaration"
@objc public var holeCount: Int
```

## Methods

### addPoint

```swift title="Declaration"
@objc(addPointX:y:) public func addPoint(_ x: CGFloat, _ y: CGFloat)
```

### addHole

```swift title="Declaration"
@objc(addHole:) public func addHole(_ path: TSWPath)
```

Defined in `Sources/ThreeObjC/Helpers/TSWExtras.swift` and module `ThreeObjC`.

