---
title: "PositionNode"
sidebar_label: "PositionNode"
description: "Reads the object position in different coordinate spaces."
---

```swift title="Declaration"
public final class PositionNode: Node
```

Reads the object position in different coordinate spaces.

## Nested Types

### Scope

```swift title="Declaration"
public enum Scope: String, Sendable, CaseIterable
```

The coordinate space scope.

#### Enumeration Cases

##### geometry

```swift title="Declaration"
case geometry
```

The geometry position attribute.

##### local

```swift title="Declaration"
case local
```

The transformed local position.

##### world

```swift title="Declaration"
case world
```

The world position.

##### view

```swift title="Declaration"
case view
```

The view-space position.

##### worldDirection

```swift title="Declaration"
case worldDirection
```

The normalized world-space position direction.

##### viewDirection

```swift title="Declaration"
case viewDirection
```

The normalized view-space position direction.

## Initializers

### init

```swift title="Declaration"
public init(_ scope: Scope)
```

Creates a position node.

## Properties

### scope

```swift title="Declaration"
public let scope: Scope
```

The selected scope.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/AccessorNodes.swift` and module `ThreeNodes`.

