---
title: "TSWVXGITexture3D"
sidebar_label: "TSWVXGITexture3D"
description: "Public class TSWVXGITexture3D in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGITexture3D: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### depth

```swift title="Declaration"
@objc public var depth: Int
```

### levelCount

```swift title="Declaration"
@objc public var levelCount: Int
```

## Methods

### load

```swift title="Declaration"
@objc(load:y:z:level:) public func load(_ x: Int, _ y: Int, _ z: Int, level: Int) -> TSWVector4
```

### sample

```swift title="Declaration"
@objc(sample:level:) public func sample(_ uvw: TSWVector3, level: CGFloat) -> TSWVector4
```

### sample (2)

```swift title="Declaration"
@objc(sample:) public func sample(_ uvw: TSWVector3) -> TSWVector4
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

