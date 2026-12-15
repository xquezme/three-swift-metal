---
title: "TSWMaterialXHextileCoordFunction"
sidebar_label: "TSWMaterialXHextileCoordFunction"
description: "Public class TSWMaterialXHextileCoordFunction in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXHextileCoordFunction: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    handler:
        @escaping @MainActor @Sendable (TSWNode, TSWNode, TSWNode, TSWNode, TSWNode, TSWNode, TSWNode) ->
        TSWMaterialXHextileCoordResult
)
```

## Methods

### call

```swift title="Declaration"
public func call(
    coord: TSWNode,
    rotation: TSWNode,
    rotationRange: TSWNode,
    scale: TSWNode,
    scaleRange: TSWNode,
    offset: TSWNode,
    offsetRange: TSWNode,
) -> TSWMaterialXHextileCoordResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

