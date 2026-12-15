---
title: "TSWColladaGeometryPrimitive"
sidebar_label: "TSWColladaGeometryPrimitive"
description: "Public class TSWColladaGeometryPrimitive in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaGeometryPrimitive: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String = ""
@objc public var material: String? = nil
```

### count

```swift title="Declaration"
@objc public var count: Int = 0
```

### inputs

```swift title="Declaration"
@objc public var inputs: [String: TSWColladaPrimitiveInput] = [:]
```

### stride

```swift title="Declaration"
@objc public var stride: Int = 0
```

### hasUV

```swift title="Declaration"
@objc public var hasUV: Bool = false
```

### vcount

```swift title="Declaration"
@objc public var vcount: [Int]? = nil
```

### p

```swift title="Declaration"
@objc public var p: [Int]? = nil
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

