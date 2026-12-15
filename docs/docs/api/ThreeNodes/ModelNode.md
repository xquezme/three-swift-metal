---
title: "ModelNode"
sidebar_label: "ModelNode"
description: "Reads model matrices and derived values."
---

```swift title="Declaration"
public final class ModelNode: Node
```

Reads model matrices and derived values.

## Nested Types

### Scope

```swift title="Declaration"
public enum Scope: String, Sendable, CaseIterable
```

The model property scope.

#### Enumeration Cases

##### worldMatrix

```swift title="Declaration"
case worldMatrix
```

The model world matrix.

##### viewMatrix

```swift title="Declaration"
case viewMatrix
```

The model view matrix.

##### normalMatrix

```swift title="Declaration"
case normalMatrix
```

The model normal matrix.

##### position

```swift title="Declaration"
case position
```

The model world position.

##### direction

```swift title="Declaration"
case direction
```

The model forward direction.

##### scale

```swift title="Declaration"
case scale
```

The model scale.

##### viewPosition

```swift title="Declaration"
case viewPosition
```

The model view position.

## Initializers

### init

```swift title="Declaration"
public init(_ scope: Scope)
```

Creates a model node.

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

