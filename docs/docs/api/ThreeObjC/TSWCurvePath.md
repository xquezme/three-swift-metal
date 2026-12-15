---
title: "TSWCurvePath"
sidebar_label: "TSWCurvePath"
description: "Public class TSWCurvePath in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCurvePath: TSWCurve
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### curves

```swift title="Declaration"
@objc public var curves: [TSWCurve3]
```

### autoClose

```swift title="Declaration"
@objc public var autoClose: Bool
```

## Methods

### add

```swift title="Declaration"
public func add(_ curve: TSWCurve3)
```

### closePath

```swift title="Declaration"
@objc public func closePath() -> TSWCurvePath
```

### getCurveLengths

```swift title="Declaration"
@objc public func getCurveLengths() -> [CGFloat]
```

### getPoints

```swift title="Declaration"
@objc public override func getPoints() -> [TSWVector3]
```

### getPoints (2)

```swift title="Declaration"
public override func getPoints(divisions: Int) -> [TSWVector3]
```

### getSpacedPoints

```swift title="Declaration"
@objc public override func getSpacedPoints() -> [TSWVector3]
```

### getSpacedPoints (2)

```swift title="Declaration"
public override func getSpacedPoints(divisions: Int) -> [TSWVector3]
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurveFacades.swift` and module `ThreeObjC`.

