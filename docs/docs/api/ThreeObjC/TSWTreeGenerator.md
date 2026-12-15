---
title: "TSWTreeGenerator"
sidebar_label: "TSWTreeGenerator"
description: "Public class TSWTreeGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTreeGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMaterial:) public init(material: TSWMaterial)
```

## Properties

### seed

```swift title="Declaration"
@objc public var seed: CGFloat
```

### levels

```swift title="Declaration"
@objc public var levels: Int
```

### trunkLength

```swift title="Declaration"
@objc public var trunkLength: CGFloat
```

### trunkRadius

```swift title="Declaration"
@objc public var trunkRadius: CGFloat
```

### radialSegments

```swift title="Declaration"
@objc public var radialSegments: Int
```

### minLength

```swift title="Declaration"
@objc public var minLength: CGFloat
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWMesh
```

Defined in `Sources/ThreeObjC/Helpers/TSWTreeGenerator.swift` and module `ThreeObjC`.

