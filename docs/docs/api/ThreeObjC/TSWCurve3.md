---
title: "TSWCurve3"
sidebar_label: "TSWCurve3"
description: "Public class TSWCurve3 in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurve3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### arcLengthDivisions

```swift title="Declaration"
@objc public var arcLengthDivisions: Int
```

## Methods

### getPoint

```swift title="Declaration"
@objc public func getPoint(_ t: CGFloat) -> TSWVector3
```

### getPointAt

```swift title="Declaration"
@objc public func getPointAt(_ u: CGFloat) -> TSWVector3
```

### getTangent

```swift title="Declaration"
@objc public func getTangent(_ t: CGFloat) -> TSWVector3
```

### getPoints

```swift title="Declaration"
@objc(getPointsWithDivisions:) public func getPoints(divisions: Int) -> [TSWVector3]
```

### getLength

```swift title="Declaration"
@objc public func getLength() -> CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurves.swift` and module `ThreeObjC`.

