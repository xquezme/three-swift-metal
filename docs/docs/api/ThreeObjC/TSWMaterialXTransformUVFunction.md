---
title: "TSWMaterialXTransformUVFunction"
sidebar_label: "TSWMaterialXTransformUVFunction"
description: "Public class TSWMaterialXTransformUVFunction in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXTransformUVFunction: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode) -> TSWNode)
```

## Methods

### call

```swift title="Declaration"
public func call(scale: TSWNode, offset: TSWNode, uv: TSWNode) -> TSWNode
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

