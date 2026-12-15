---
title: "MaterialReferenceNode"
sidebar_label: "MaterialReferenceNode"
description: "References a material property as a uniform value."
---

```swift title="Declaration"
public final class MaterialReferenceNode: UniformNode
```

References a material property as a uniform value.

## Initializers

### init

```swift title="Declaration"
public init(_ property: String, _ uniformType: String, _ material: Material? = nil)
```

Creates a material reference node.

## Properties

### property

```swift title="Declaration"
public let property: String
```

The property name on the material.

### uniformType

```swift title="Declaration"
public let uniformType: String
```

The uniform type used to represent the property.

### material

```swift title="Declaration"
public let material: Material?
```

The material that owns the property, or `nil` to use the builder material.

### isMaterialReferenceNode

```swift title="Declaration"
public var isMaterialReferenceNode: Bool
```

Whether this object is a material reference node.

## Methods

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

Defined in `Sources/ThreeNodes/Materials/MaterialReferenceNode.swift` and module `ThreeNodes`.

