---
title: "TSWCurvesModule"
sidebar_label: "TSWCurvesModule"
description: "Public class TSWCurvesModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurvesModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id:) public init(
    params: TSWCurvesParams,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String,
)
```

### init (3)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id2:) public init(
    params: TSWCurveSet,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String,
)
```

### init (4)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id3:) public init(
    params: TSWColorGradingParams,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String,
)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWCurvesParams
```

## Methods

### applyPixel

```swift title="Declaration"
@objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor
```

### reset

```swift title="Declaration"
@objc(reset) public func reset()
```

### updateUI

```swift title="Declaration"
@objc(updateUI) public func updateUI()
```

### toJSON

```swift title="Declaration"
@objc(toJSON) public func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
@objc(fromJSON:) public func fromJSON(_ json: [String: Any])
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

