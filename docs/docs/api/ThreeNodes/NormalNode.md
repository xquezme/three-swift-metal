---
title: "NormalNode"
sidebar_label: "NormalNode"
description: "Reads the object normal in different coordinate spaces."
---

```swift title="Declaration"
public final class NormalNode: Node
```

Reads the object normal in different coordinate spaces.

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

The geometry normal attribute.

##### local

```swift title="Declaration"
case local
```

The local-space normal.

##### view

```swift title="Declaration"
case view
```

The view-space normal.

##### world

```swift title="Declaration"
case world
```

The world-space normal.

## Initializers

### init

```swift title="Declaration"
public init(_ scope: Scope)
```

Creates a normal node.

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

