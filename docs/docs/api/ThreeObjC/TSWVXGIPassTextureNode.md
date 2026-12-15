---
title: "TSWVXGIPassTextureNode"
sidebar_label: "TSWVXGIPassTextureNode"
description: "Public class TSWVXGIPassTextureNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGIPassTextureNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithNode:isAO:) public init(node: TSWVXGINode, isAO: Bool)
```

## Properties

### node

```swift title="Declaration"
@objc public var node: TSWVXGINode
```

### isAO

```swift title="Declaration"
@objc public var isAO: Bool
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture?
```

## Methods

### evaluate

```swift title="Declaration"
@objc(evaluate:normal:sample:screenCoordinate:) public func evaluate(
    _ position: TSWVector3,
    _ normal: TSWVector3,
    sample: CGFloat,
    screenCoordinate: TSWVector2?,
) -> CGFloat
```

### evaluateSample

```swift title="Declaration"
@objc(evaluateSample:normal:sample:screenCoordinate:) public func evaluateSample(
    _ position: TSWVector3,
    _ normal: TSWVector3,
    sample: CGFloat,
    screenCoordinate: TSWVector2?,
) -> TSWVXGISample
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

