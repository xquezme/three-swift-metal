---
title: "TSWImportedCubeModule"
sidebar_label: "TSWImportedCubeModule"
description: "Public class TSWImportedCubeModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWImportedCubeModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithId:cubeInfo:onChange:onRemove:) public init(
    id: String,
    cubeInfo: TSWImportedCubeInfo,
    onChange: ((TSWModule) -> Void)?,
    onRemove: ((String) -> Void)?,
)
```

## Properties

### params

```swift title="Declaration"
@objc public var params: TSWImportedCubeParams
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

