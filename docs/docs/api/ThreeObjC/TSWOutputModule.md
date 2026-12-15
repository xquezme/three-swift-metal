---
title: "TSWOutputModule"
sidebar_label: "TSWOutputModule"
description: "Public class TSWOutputModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWOutputModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithParams:onChange:) public init(params: TSWOutputParams, onChange: ((TSWModule) -> Void)?)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWOutputParams
```

## Methods

### setFileName

```swift title="Declaration"
@objc(setFileName:) public func setFileName(_ fileName: String)
```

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

