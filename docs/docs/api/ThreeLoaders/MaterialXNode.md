---
title: "MaterialXNode"
sidebar_label: "MaterialXNode"
description: "One MaterialX XML node in a parsed document."
---

```swift title="Declaration"
public final class MaterialXNode: Hashable
```

One MaterialX XML node in a parsed document.

```js
const node = document.parseNode( nodeXML );
const color = node.getNode();
```

```swift
let node = document.parseNode(nodeXML)
let color = node.getNode()
```

## Initializers

### init

```swift title="Declaration"
public init(materialX: MaterialXDocument, nodeXML: MaterialXXMLNode, nodePath: String = "")
```

Creates a MaterialX node.

```js
const node = new MaterialXNode( document, nodeXML, 'materials' );
```

```swift
let node = MaterialXNode(materialX: document, nodeXML: nodeXML, nodePath: "materials")
```

## Properties

### materialX

```swift title="Declaration"
public let materialX: MaterialXDocument
```

The document that owns the node.

### nodeXML

```swift title="Declaration"
public let nodeXML: MaterialXXMLNode
```

The source XML node.

### nodePath

```swift title="Declaration"
public let nodePath: String
```

The document path of the node.

### parent

```swift title="Declaration"
public weak var parent: MaterialXNode?
```

The parent node.

### node

```swift title="Declaration"
public var node: Node?
```

The cached default TSL node.

### children

```swift title="Declaration"
public var children: [MaterialXNode] = []
```

Child nodes in document order.

### element

```swift title="Declaration"
public var element: String
```

The XML element name.

### nodeGraph

```swift title="Declaration"
public var nodeGraph: String?
```

The referenced nodegraph attribute.

### nodeName

```swift title="Declaration"
public var nodeName: String?
```

The referenced node name attribute.

### interfaceName

```swift title="Declaration"
public var interfaceName: String?
```

The interface input name attribute.

### output

```swift title="Declaration"
public var output: String?
```

The output name attribute.

### name

```swift title="Declaration"
public var name: String?
```

The node name attribute.

### type

```swift title="Declaration"
public var type: String?
```

The node type attribute.

### value

```swift title="Declaration"
public var value: String?
```

The node value attribute.

### referencePath

```swift title="Declaration"
public var referencePath: String?
```

The document path of the node this node references.

### hasReference

```swift title="Declaration"
public var hasReference: Bool
```

Whether the node has a reference path.

### isConst

```swift title="Declaration"
public var isConst: Bool
```

Whether the node is a constant input.

### nodeDef

```swift title="Declaration"
public var nodeDef: MaterialXNodeDef?
```

The resolved node definition, or `nil` when the category is unknown.

## Methods

### operator ==

```swift title="Declaration"
public nonisolated static func == (lhs: MaterialXNode, rhs: MaterialXNode) -> Bool
```

Compares two nodes by object identity.

### hash

```swift title="Declaration"
public nonisolated func hash(into hasher: inout Hasher)
```

Hashes the object identity of the node.

### getNodeGraph

```swift title="Declaration"
public func getNodeGraph() -> MaterialXNode?
```

Returns the enclosing nodegraph, or `nil`.

### getRoot

```swift title="Declaration"
public func getRoot() -> MaterialXNode
```

Returns the root document node.

### getReferencedNode

```swift title="Declaration"
public func getReferencedNode() -> MaterialXNode?
```

Returns the referenced node, or `nil`.

### hasDeclaredOutput

```swift title="Declaration"
public func hasDeclaredOutput(_ name: String?) -> Bool
```

Returns whether the node definition declares an output with the given name.

### getNodeDefInputType

```swift title="Declaration"
public func getNodeDefInputType(_ name: String) -> String?
```

Returns the declared type of a node definition input.

### getDefaultInputNode

```swift title="Declaration"
public func getDefaultInputNode(_ name: String) -> Node?
```

Returns the default node for a node definition input.

### getDefaultInputNodes

```swift title="Declaration"
public func getDefaultInputNodes() -> [String: Node]
```

Returns defaults for all node definition inputs that have constant values.

### getColorSpaceNode

```swift title="Declaration"
public func getColorSpaceNode() -> MaterialXUVSpaceFunction?
```

Returns the color space conversion function for this texture.

### logUnsupportedNode

```swift title="Declaration"
public func logUnsupportedNode()
```

Reports an unsupported node category.

### getTextureAddressMode

```swift title="Declaration"
public func getTextureAddressMode(_ inputName: String) -> String
```

Returns the address mode for a texture input.

### getTextureAddressModes

```swift title="Declaration"
public func getTextureAddressModes() -> MaterialXTextureAddressModes
```

Returns the U and V texture address modes.

### getValueInput

```swift title="Declaration"
public func getValueInput() -> MaterialXNode
```

Follows an interface name binding to its source input.

### getTexture

```swift title="Declaration"
public func getTexture() -> TextureNode?
```

Loads the texture referenced by this input and returns its texture node.

### getClassFromType

```swift title="Declaration"
public func getClassFromType(_ type: String?) -> MaterialXNodeConverter?
```

Returns a converter from a node to the given MaterialX type.

### toBooleanNode

```swift title="Declaration"
public func toBooleanNode(_ node: Node) -> Node
```

Converts a node to a boolean node.

### getNode

```swift title="Declaration"
public func getNode(out: String? = nil) -> Node
```

Builds the TSL node for this MaterialX node.

```js
const node = nodeX.getNode( 'out' );
```

```swift
let node = nodeX.getNode(out: "out")
```

### getChildByName

```swift title="Declaration"
public func getChildByName(_ name: String) -> MaterialXNode?
```

Returns the first child node with the given name.

### getNodes

```swift title="Declaration"
public func getNodes() -> [String: Node?]
```

Returns the TSL nodes for all children keyed by input name.

### getInputTypes

```swift title="Declaration"
public func getInputTypes() -> [String: String?]
```

Returns the input types of all children keyed by input name.

### declaresInput

```swift title="Declaration"
public func declaresInput(_ name: String) -> Bool
```

Returns whether this node declares an input with the given name.

### getNodeByName

```swift title="Declaration"
public func getNodeByName(_ name: String) -> Node?
```

Returns the TSL node for an input by name.

### getNodesByNames

```swift title="Declaration"
public func getNodesByNames(_ names: String...) -> [Node?]
```

Returns input nodes in the requested order.

### getNodesByNames (2)

```swift title="Declaration"
public func getNodesByNames(_ names: [String]) -> [Node?]
```

Returns input nodes for an array of names.

### getValue

```swift title="Declaration"
public func getValue() -> String
```

Returns the trimmed value attribute.

### getVector

```swift title="Declaration"
public func getVector() -> [CGFloat]
```

Returns the value attribute parsed as a vector.

### getAttribute

```swift title="Declaration"
public func getAttribute(_ name: String) -> String?
```

Returns an attribute value by name.

### getRecursiveAttribute

```swift title="Declaration"
public func getRecursiveAttribute(_ name: String) -> String?
```

Returns an attribute value from this node or its ancestors.

### setMaterial

```swift title="Declaration"
public func setMaterial(_ material: NodeMaterial, out: String? = nil)
```

Applies this node as a surface or shader input to a material.

### toNodeGraphMaterial

```swift title="Declaration"
public func toNodeGraphMaterial() -> MeshBasicNodeMaterial
```

Builds a basic material from a standalone nodegraph.

### resolveSurfaceShaderNode

```swift title="Declaration"
public func resolveSurfaceShaderNode(_ nodeX: MaterialXNode?) -> MaterialXNode?
```

Resolves the surface shader node through reference and implementation chains.

### toSurfaceMaterial

```swift title="Declaration"
public func toSurfaceMaterial() -> NodeMaterial
```

Builds a surface material for a surfacematerial node.

### toMaterials

```swift title="Declaration"
public func toMaterials(materialName: String? = nil) -> [String: NodeMaterial]
```

Builds materials for all surfacematerial children or standalone nodegraphs.

### add

```swift title="Declaration"
public func add(_ materialXNode: MaterialXNode)
```

Adds a child node.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

