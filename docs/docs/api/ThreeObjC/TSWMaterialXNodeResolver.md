---
title: "TSWMaterialXNodeResolver"
sidebar_label: "TSWMaterialXNodeResolver"
description: "Public class TSWMaterialXNodeResolver in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNodeResolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @MainActor @Sendable (TSWMaterialXNode, String?) -> TSWNode?)
```

## Methods

### resolve

```swift title="Declaration"
@objc(resolveNode:out:) public func resolve(_ node: TSWMaterialXNode, out: String?) -> TSWNode?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

