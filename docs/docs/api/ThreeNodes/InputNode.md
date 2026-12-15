---
title: "InputNode"
sidebar_label: "InputNode"
description: "Base class for nodes that hold a Swift input value."
---

```swift title="Declaration"
open class InputNode: Node
```

Base class for nodes that hold a Swift input value.

## Initializers

### init

```swift title="Declaration"
public init(_ value: Any, nodeType: String? = nil)
```

Creates an input node from a Swift value and optional type.

## Properties

### value

```swift title="Declaration"
public var value: Any
```

The current input value.

### precision

```swift title="Declaration"
public var precision: String?
```

An optional shader precision qualifier.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
open override func getNodeType(_ builder: NodeBuilder) -> String
```

### getInputType

```swift title="Declaration"
open func getInputType(_ builder: NodeBuilder) -> String
```

Returns the input type used for bindings.

### setPrecision

```swift title="Declaration"
public func setPrecision(_ precision: String?) -> Self
```

Sets the shader precision.

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

