---
title: "CameraNode"
sidebar_label: "CameraNode"
description: "Reads camera properties and matrices."
---

```swift title="Declaration"
public final class CameraNode: Node
```

Reads camera properties and matrices.

## Nested Types

### Scope

```swift title="Declaration"
public enum Scope: String, Sendable, CaseIterable
```

The camera property scope.

#### Enumeration Cases

##### position

```swift title="Declaration"
case position
```

The camera world position.

##### viewMatrix

```swift title="Declaration"
case viewMatrix
```

The camera view matrix.

##### projectionMatrix

```swift title="Declaration"
case projectionMatrix
```

The camera projection matrix.

##### normalMatrix

```swift title="Declaration"
case normalMatrix
```

The camera normal matrix.

## Initializers

### init

```swift title="Declaration"
public init(_ scope: Scope)
```

Creates a camera node.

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

