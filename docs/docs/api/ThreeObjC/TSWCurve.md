---
title: "TSWCurve"
sidebar_label: "TSWCurve"
description: "Public class TSWCurve in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurve: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(curve3: TSWCurve3)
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

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

## Methods

### getPoint

```swift title="Declaration"
@objc public func getPoint(_ t: CGFloat) -> TSWVector3
```

### getPoint (2)

```swift title="Declaration"
public func getPoint(_ t: CGFloat, optionalTarget: TSWVector3) -> TSWVector3
```

### getPointAt

```swift title="Declaration"
@objc public func getPointAt(_ u: CGFloat) -> TSWVector3
```

### getPointAt (2)

```swift title="Declaration"
public func getPointAt(_ u: CGFloat, optionalTarget: TSWVector3) -> TSWVector3
```

### getTangent

```swift title="Declaration"
@objc public func getTangent(_ t: CGFloat) -> TSWVector3
```

### getTangent (2)

```swift title="Declaration"
public func getTangent(_ t: CGFloat, optionalTarget: TSWVector3) -> TSWVector3
```

### getTangentAt

```swift title="Declaration"
@objc public func getTangentAt(_ u: CGFloat) -> TSWVector3
```

### getTangentAt (2)

```swift title="Declaration"
public func getTangentAt(_ u: CGFloat, optionalTarget: TSWVector3) -> TSWVector3
```

### getPoints

```swift title="Declaration"
@objc public func getPoints() -> [TSWVector3]
```

### getPoints (2)

```swift title="Declaration"
public func getPoints(divisions: Int) -> [TSWVector3]
```

### getSpacedPoints

```swift title="Declaration"
@objc public func getSpacedPoints() -> [TSWVector3]
```

### getSpacedPoints (2)

```swift title="Declaration"
public func getSpacedPoints(divisions: Int) -> [TSWVector3]
```

### getLength

```swift title="Declaration"
@objc public func getLength() -> CGFloat
```

### getLengths

```swift title="Declaration"
@objc public func getLengths() -> [CGFloat]
```

### getLengths (2)

```swift title="Declaration"
public func getLengths(divisions: Int) -> [CGFloat]
```

### updateArcLengths

```swift title="Declaration"
@objc public func updateArcLengths()
```

### getUtoTmapping

```swift title="Declaration"
@objc public func getUtoTmapping(_ u: CGFloat) -> CGFloat
```

### getUtoTmapping (2)

```swift title="Declaration"
public func getUtoTmapping(_ u: CGFloat, distance: CGFloat) -> CGFloat
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWCurve
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWCurve) -> TSWCurve
```

### toJSON

```swift title="Declaration"
@objc public func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public func fromJSON(_ json: [String: Any]) -> TSWCurve
```

### computeFrenetFrames

```swift title="Declaration"
public func computeFrenetFrames(segments: Int) -> TSWFrenetFrames
```

### computeFrenetFrames (2)

```swift title="Declaration"
public func computeFrenetFrames(segments: Int, closed: Bool) -> TSWFrenetFrames
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurveFacades.swift` and module `ThreeObjC`.

