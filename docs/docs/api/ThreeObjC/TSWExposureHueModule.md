---
title: "TSWExposureHueModule"
sidebar_label: "TSWExposureHueModule"
description: "Public class TSWExposureHueModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWExposureHueModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id:) public init(
    params: TSWExposureHueParams,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String,
)
```

### init (3)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id2:) public init(
    params: TSWColorGradingParams,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String,
)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWExposureHueParams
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

### toJSON

```swift title="Declaration"
@objc(toJSON) public func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
@objc(fromJSON:) public func fromJSON(_ json: [String: Any])
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

