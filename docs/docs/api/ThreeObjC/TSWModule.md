---
title: "TSWModule"
sidebar_label: "TSWModule"
description: "Public class TSWModule in ThreeObjC."
---

```swift title="Declaration"
public class TSWModule: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithId:name:params:) public init(id: String, name: String, params: [String: Any])
```

## Properties

### id

```swift title="Declaration"
@objc public var id: String
```

### name

```swift title="Declaration"
@objc public var name: String
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWModule) -> Void)?
```

### onRemove

```swift title="Declaration"
@objc public var onRemove: ((String) -> Void)?
```

### dragAndDrop

```swift title="Declaration"
@objc public var dragAndDrop: Bool
```

### rawParams

```swift title="Declaration"
@objc public var rawParams: [String: Any]
```

## Methods

### apply

```swift title="Declaration"
@objc(apply:) public func apply(_ buffer: [CGFloat]) -> [CGFloat]
```

### applyPixel

```swift title="Declaration"
@objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor
```

### onParamChange

```swift title="Declaration"
@objc(onParamChange) public func onParamChange()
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

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

