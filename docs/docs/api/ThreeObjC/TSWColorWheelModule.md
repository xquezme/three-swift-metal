---
title: "TSWColorWheelModule"
sidebar_label: "TSWColorWheelModule"
description: "Public class TSWColorWheelModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWColorWheelModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithMode:title:initialParams:onChange:onRemove:id:) public init(
    mode: String,
    title: String,
    initialParams: TSWColorWheelValues,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String?,
)
```

### init (2)

```swift title="Declaration"
@objc(initWithMode:title:initialParams:onChange:onRemove:id2:) public init(
    mode: String,
    title: String,
    initialParams: TSWColorGradingParams,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
    id: String?,
)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWColorWheelValues
```

### mode

```swift title="Declaration"
@objc public var mode: String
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

