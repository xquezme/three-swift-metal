---
title: "TSWShapePath"
sidebar_label: "TSWShapePath"
description: "Public class TSWShapePath in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShapePath: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### subPathCount

```swift title="Declaration"
@objc public var subPathCount: Int
```

## Methods

### moveTo

```swift title="Declaration"
@objc(moveToX:y:) @discardableResult public func moveTo(_ x: CGFloat, _ y: CGFloat) -> TSWShapePath
```

### lineTo

```swift title="Declaration"
@objc(lineToX:y:) @discardableResult public func lineTo(_ x: CGFloat, _ y: CGFloat) -> TSWShapePath
```

### quadraticCurveTo

```swift title="Declaration"
public func quadraticCurveTo(_ cpx: CGFloat, _ cpy: CGFloat, _ x: CGFloat, _ y: CGFloat) -> TSWShapePath
```

### toShapes

```swift title="Declaration"
@objc(toShapes) public func toShapes() -> [TSWShape]
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

