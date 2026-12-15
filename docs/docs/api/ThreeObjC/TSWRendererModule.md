---
title: "TSWRendererModule"
sidebar_label: "TSWRendererModule"
description: "Public class TSWRendererModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWRendererModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithParams:onChange:onRendererChange:) public init(
    params: TSWRendererParams,
    onChange: ((TSWModule) -> Void)?,
    onRendererChange: ((TSWRendererModule) -> Void)?,
)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWRendererParams
```

### defaultToneMapping

```swift title="Declaration"
@objc public var defaultToneMapping: Int
```

### defaultExposure

```swift title="Declaration"
@objc public var defaultExposure: Double
```

### onRendererChange

```swift title="Declaration"
@objc public var onRendererChange: ((TSWRendererModule) -> Void)?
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

