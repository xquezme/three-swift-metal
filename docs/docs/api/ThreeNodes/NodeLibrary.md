---
title: "NodeLibrary"
sidebar_label: "NodeLibrary"
description: "Maps standard material and tone-mapping types to node implementations."
---

```swift title="Declaration"
public final class NodeLibrary
```

Maps standard material and tone-mapping types to node implementations.

```js
const library = new NodeLibrary();
library.addMaterial( MeshBasicNodeMaterial, 'MeshBasicMaterial' );
const nodeMaterial = library.fromMaterial( new MeshBasicMaterial() );
```

```swift
let library = NodeLibrary()
library.addMaterial(MeshBasicNodeMaterial.self, materialClassType: "MeshBasicMaterial")
let nodeMaterial = library.fromMaterial(MeshBasicMaterial())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty node library.

## Properties

### materialNodes

```swift title="Declaration"
public private(set) var materialNodes: [String: NodeMaterial.Type] = [:]
```

Node material classes keyed by material type.

### toneMappingNodes

```swift title="Declaration"
public private(set) var toneMappingNodes: [Int: (Node, Node) -> Node] = [:]
```

Tone-mapping node functions keyed by tone-mapping constant.

## Methods

### fromMaterial

```swift title="Declaration"
public func fromMaterial(_ material: Material) -> Material?
```

Returns the matching node material for a material.

Node materials and node material instances return themselves. Other material types
create the registered node material and copy the source material properties.

- Parameter material: The source material.
- Returns: The matching node material, or `nil` when no type is registered.

### addToneMapping

```swift title="Declaration"
public func addToneMapping(_ toneMappingNode: @escaping (Node, Node) -> Node, _ toneMapping: Int)
```

Adds a tone-mapping node function for a tone-mapping constant.

### getToneMappingFunction

```swift title="Declaration"
public func getToneMappingFunction(_ toneMapping: Int) -> ((Node, Node) -> Node)?
```

Returns the tone-mapping node function for a tone-mapping constant.

### getMaterialNodeClass

```swift title="Declaration"
public func getMaterialNodeClass(_ materialType: String) -> NodeMaterial.Type?
```

Returns the node material class registered for a material type.

### addMaterial

```swift title="Declaration"
public func addMaterial(_ materialNodeClass: NodeMaterial.Type, materialClassType: String)
```

Adds a node material class for a material type.

Defined in `Sources/ThreeNodes/Materials/NodeLibrary.swift` and module `ThreeNodes`.

