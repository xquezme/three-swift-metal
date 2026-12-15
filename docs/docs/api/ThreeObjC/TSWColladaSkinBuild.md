---
title: "TSWColladaSkinBuild"
sidebar_label: "TSWColladaSkinBuild"
description: "Public class TSWColladaSkinBuild in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaSkinBuild: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    joints: [TSWColladaSkinJoint],
    indices: TSWColladaParserSource,
    weights: TSWColladaParserSource,
    bindMatrix: TSWMatrix4,
)
```

## Properties

### joints

```swift title="Declaration"
@objc public var joints: [TSWColladaSkinJoint]
```

### indices

```swift title="Declaration"
@objc public var indices: TSWColladaParserSource
```

### weights

```swift title="Declaration"
@objc public var weights: TSWColladaParserSource
```

### bindMatrix

```swift title="Declaration"
@objc public var bindMatrix: TSWMatrix4
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

