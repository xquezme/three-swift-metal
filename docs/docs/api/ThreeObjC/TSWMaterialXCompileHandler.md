---
title: "TSWMaterialXCompileHandler"
sidebar_label: "TSWMaterialXCompileHandler"
description: "Public class TSWMaterialXCompileHandler in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXCompileHandler: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    handler: @escaping @MainActor @Sendable (TSWMaterialXNode, String?, TSWMaterialXCompileContext) -> TSWNode?
)
```

## Methods

### call

```swift title="Declaration"
public func call(node: TSWMaterialXNode, out: String?, context: TSWMaterialXCompileContext) -> TSWNode?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

