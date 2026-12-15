---
title: "TSWMaterialXHextileBlendFunction"
sidebar_label: "TSWMaterialXHextileBlendFunction"
description: "Public class TSWMaterialXHextileBlendFunction in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXHextileBlendFunction: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode) -> TSWNode)
```

## Methods

### call

```swift title="Declaration"
public func call(luminanceWeights: TSWNode, tileWeights: TSWNode, falloff: TSWNode) -> TSWNode
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

