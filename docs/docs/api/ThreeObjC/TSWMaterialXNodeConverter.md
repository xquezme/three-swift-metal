---
title: "TSWMaterialXNodeConverter"
sidebar_label: "TSWMaterialXNodeConverter"
description: "Public class TSWMaterialXNodeConverter in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNodeConverter: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @MainActor @Sendable (TSWNode) -> TSWNode)
```

## Methods

### call

```swift title="Declaration"
@objc(callWithNode:) public func call(_ node: TSWNode) -> TSWNode
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

