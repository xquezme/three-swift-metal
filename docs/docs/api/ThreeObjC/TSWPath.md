---
title: "TSWPath"
sidebar_label: "TSWPath"
description: "Public class TSWPath in ThreeObjC."
---

```swift title="Declaration"
public class TSWPath: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### pointCount

```swift title="Declaration"
@objc public var pointCount: Int
```

## Methods

### moveTo

```swift title="Declaration"
@objc(moveToX:y:) public func moveTo(_ x: CGFloat, _ y: CGFloat)
```

### lineTo

```swift title="Declaration"
@objc(lineToX:y:) public func lineTo(_ x: CGFloat, _ y: CGFloat)
```

### quadraticCurveTo

```swift title="Declaration"
@objc(quadraticCurveToCPX:cpY:x:y:) public func quadraticCurveTo(
    _ cpx: CGFloat,
    _ cpy: CGFloat,
    _ x: CGFloat,
    _ y: CGFloat,
)
```

### bezierCurveTo

```swift title="Declaration"
public func bezierCurveTo(
    _ cpx1: CGFloat,
    _ cpy1: CGFloat,
    _ cpx2: CGFloat,
    _ cpy2: CGFloat,
    _ x: CGFloat,
    _ y: CGFloat,
)
```

Defined in `Sources/ThreeObjC/Helpers/TSWExtras.swift` and module `ThreeObjC`.

