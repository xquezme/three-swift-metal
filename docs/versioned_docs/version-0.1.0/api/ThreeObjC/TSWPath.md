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
@objc(moveToX:y:) public func moveTo(_ x: Float, _ y: Float)
```

### lineTo

```swift title="Declaration"
@objc(lineToX:y:) public func lineTo(_ x: Float, _ y: Float)
```

### quadraticCurveTo

```swift title="Declaration"
@objc(quadraticCurveToCPX:cpY:x:y:) public func quadraticCurveTo(_ cpx: Float, _ cpy: Float, _ x: Float, _ y: Float)
```

### bezierCurveTo

```swift title="Declaration"
public func bezierCurveTo(_ cpx1: Float, _ cpy1: Float, _ cpx2: Float, _ cpy2: Float, _ x: Float, _ y: Float)
```

Defined in `Sources/ThreeObjC/TSWExtras.swift` and module `ThreeObjC`.

