---
title: "TSWSatVibranceModule"
sidebar_label: "TSWSatVibranceModule"
description: "Public class TSWSatVibranceModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWSatVibranceModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithParams:onChange:onRemove:id:) public init(
    params: TSWSatVibranceParams,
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
@objc public var params: TSWSatVibranceParams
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

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

