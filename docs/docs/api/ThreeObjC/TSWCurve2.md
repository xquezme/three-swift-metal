---
title: "TSWCurve2"
sidebar_label: "TSWCurve2"
description: "Public class TSWCurve2 in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurve2: NSObject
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

## Methods

### getPoint

```swift title="Declaration"
@objc public func getPoint(_ t: CGFloat) -> TSWVector2
```

### getPointAt

```swift title="Declaration"
@objc public func getPointAt(_ u: CGFloat) -> TSWVector2
```

### getPoints

```swift title="Declaration"
@objc(getPointsWithDivisions:) public func getPoints(divisions: Int) -> [TSWVector2]
```

### getLength

```swift title="Declaration"
@objc public func getLength() -> CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurves.swift` and module `ThreeObjC`.

