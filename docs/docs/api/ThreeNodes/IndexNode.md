---
title: "IndexNode"
sidebar_label: "IndexNode"
description: "Index values exposed by the shader stage."
---

```swift title="Declaration"
public final class IndexNode: Node
```

Index values exposed by the shader stage.

## Nested Types

### Scope

```swift title="Declaration"
public enum Scope: String, Sendable, CaseIterable
```

The index scope.

#### Enumeration Cases

##### vertex

```swift title="Declaration"
case vertex
```

The vertex index.

##### instance

```swift title="Declaration"
case instance
```

The instance or compute invocation index.

##### subgroup

```swift title="Declaration"
case subgroup
```

The subgroup index.

##### invocationLocal

```swift title="Declaration"
case invocationLocal
```

The invocation index within a workgroup.

##### invocationSubgroup

```swift title="Declaration"
case invocationSubgroup
```

The invocation index within a subgroup.

##### draw

```swift title="Declaration"
case draw
```

The draw call index.

## Initializers

### init

```swift title="Declaration"
public init(_ scope: Scope)
```

Creates an index node.

## Properties

### scope

```swift title="Declaration"
public let scope: Scope
```

The index scope.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

