---
title: "MaterialXScope"
sidebar_label: "MaterialXScope"
description: "The evaluation scope of one MaterialX node instance."
---

```swift title="Declaration"
public final class MaterialXScope
```

The evaluation scope of one MaterialX node instance.

```js
const scope = document.getScope( nodeX );
```

```swift
let scope = document.getScope(nodeX)
```

## Initializers

### init

```swift title="Declaration"
public init(
    instance: MaterialXNode,
    nodeDef: MaterialXNodeDef,
    graph: MaterialXNode,
    parent: MaterialXScope?,
)
```

Creates a scope.

## Properties

### instance

```swift title="Declaration"
public let instance: MaterialXNode
```

The node instance that owns the scope.

### nodeDef

```swift title="Declaration"
public let nodeDef: MaterialXNodeDef
```

The node definition of the instance.

### graph

```swift title="Declaration"
public let graph: MaterialXNode
```

The implementation nodegraph.

### parent

```swift title="Declaration"
public let parent: MaterialXScope?
```

The enclosing scope.

### nodes

```swift title="Declaration"
public var nodes: [MaterialXNode: Node] = [:]
```

Cached TSL nodes keyed by MaterialX node.

### childScopes

```swift title="Declaration"
public var childScopes: [MaterialXNode: MaterialXScope] = [:]
```

Nested scopes keyed by node instance.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

