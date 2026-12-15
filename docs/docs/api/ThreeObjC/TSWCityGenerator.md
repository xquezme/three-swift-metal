---
title: "TSWCityGenerator"
sidebar_label: "TSWCityGenerator"
description: "Public class TSWCityGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCityGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWCityGeneratorOptions)
```

## Properties

### towerCount

```swift title="Declaration"
@objc public var towerCount: Int
```

### blockWidth

```swift title="Declaration"
@objc public var blockWidth: CGFloat
```

### blockDepth

```swift title="Declaration"
@objc public var blockDepth: CGFloat
```

### cityWidth

```swift title="Declaration"
@objc public var cityWidth: CGFloat
```

### cityDepth

```swift title="Declaration"
@objc public var cityDepth: CGFloat
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWGroup
```

### buildProxy

```swift title="Declaration"
@objc public func buildProxy() -> TSWObject3D
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWCityGenerator.swift` and module `ThreeObjC`.

