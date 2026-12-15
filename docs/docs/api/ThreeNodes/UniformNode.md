---
title: "UniformNode"
sidebar_label: "UniformNode"
description: "A uniform node whose value is packed into the material constant buffer."
---

```swift title="Declaration"
open class UniformNode: InputNode
```

A uniform node whose value is packed into the material constant buffer.

## Initializers

### init

```swift title="Declaration"
public init(_ value: Any, nodeType: String? = nil, group: UniformGroupNode? = nil)
```

Creates a uniform node.

## Properties

### isUniformNode

```swift title="Declaration"
public var isUniformNode: Bool
```

Whether this object is a uniform node.

### uniformName

```swift title="Declaration"
public var uniformName: String = ""
/// The uniform group this node belongs to.
```

The optional debug name of the uniform.

### groupNode

```swift title="Declaration"
public var groupNode: UniformGroupNode
```

## Methods

### setName

```swift title="Declaration"
public func setName(_ name: String) -> Self
```

Sets the debug name.

### setGroup

```swift title="Declaration"
public func setGroup(_ group: UniformGroupNode) -> Self
```

Sets the uniform group.

### getGroup

```swift title="Declaration"
public func getGroup() -> UniformGroupNode
```

Returns the uniform group.

### setValue

```swift title="Declaration"
public func setValue(_ value: Any)
```

Sets the uniform value.

### getValue

```swift title="Declaration"
public func getValue() -> Any
```

Returns the uniform value.

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getHash

```swift title="Declaration"
override public func getHash(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

