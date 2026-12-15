---
title: "TSWMaterialXLibraryNode"
sidebar_label: "TSWMaterialXLibraryNode"
description: "Public class TSWMaterialXLibraryNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXLibraryNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String,
    params: [String],
    usesNode: Bool,
    handler: @escaping @MainActor @Sendable ([TSWNode], TSWMaterialXNode?) -> TSWNode,
)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### params

```swift title="Declaration"
@objc public var params: [String]
```

### usesNode

```swift title="Declaration"
@objc public var usesNode: Bool
```

## Methods

### call

```swift title="Declaration"
public func call(nodes: [TSWNode], node: TSWMaterialXNode?) -> TSWNode
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

