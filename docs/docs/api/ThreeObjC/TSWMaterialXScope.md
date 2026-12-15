---
title: "TSWMaterialXScope"
sidebar_label: "TSWMaterialXScope"
description: "Public class TSWMaterialXScope in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXScope: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    instance: TSWMaterialXNode,
    nodeDef: TSWMaterialXNodeDef,
    graph: TSWMaterialXNode,
    parent: TSWMaterialXScope?,
)
```

## Properties

### instance

```swift title="Declaration"
@objc public var instance: TSWMaterialXNode
```

### nodeDef

```swift title="Declaration"
@objc public var nodeDef: TSWMaterialXNodeDef
```

### graph

```swift title="Declaration"
@objc public var graph: TSWMaterialXNode
```

### parent

```swift title="Declaration"
@objc public var parent: TSWMaterialXScope?
```

### nodeCount

```swift title="Declaration"
@objc public var nodeCount: Int
```

### childScopeCount

```swift title="Declaration"
@objc public var childScopeCount: Int
```

## Methods

### childScope

```swift title="Declaration"
public func childScope(for node: TSWMaterialXNode) -> TSWMaterialXScope?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

