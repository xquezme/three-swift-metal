---
title: "TSWMaterialXNode"
sidebar_label: "TSWMaterialXNode"
description: "Public class TSWMaterialXNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(materialX: TSWMaterialXDocument, nodeXML: TSWMaterialXXMLNode, nodePath: String)
```

## Properties

### materialX

```swift title="Declaration"
@objc public var materialX: TSWMaterialXDocument
```

### nodeXML

```swift title="Declaration"
@objc public var nodeXML: TSWMaterialXXMLNode
```

### nodePath

```swift title="Declaration"
@objc public var nodePath: String
```

### parent

```swift title="Declaration"
@objc public var parent: TSWMaterialXNode?
```

### node

```swift title="Declaration"
@objc public var node: TSWNode?
```

### children

```swift title="Declaration"
@objc public var children: [TSWMaterialXNode]
```

### element

```swift title="Declaration"
@objc public var element: String
```

### nodeGraph

```swift title="Declaration"
@objc public var nodeGraph: String?
```

### nodeName

```swift title="Declaration"
@objc public var nodeName: String?
```

### interfaceName

```swift title="Declaration"
@objc public var interfaceName: String?
```

### output

```swift title="Declaration"
@objc public var output: String?
```

### name

```swift title="Declaration"
@objc public var name: String?
```

### type

```swift title="Declaration"
@objc public var type: String?
```

### valueText

```swift title="Declaration"
@objc public var valueText: String?
```

### referencePath

```swift title="Declaration"
@objc public var referencePath: String?
```

### hasReference

```swift title="Declaration"
@objc public var hasReference: Bool
```

### isConst

```swift title="Declaration"
@objc public var isConst: Bool
```

### nodeDef

```swift title="Declaration"
@objc public var nodeDef: TSWMaterialXNodeDef?
```

## Methods

### getNodeGraph

```swift title="Declaration"
@objc public func getNodeGraph() -> TSWMaterialXNode?
```

### getRoot

```swift title="Declaration"
@objc public func getRoot() -> TSWMaterialXNode
```

### getReferencedNode

```swift title="Declaration"
@objc public func getReferencedNode() -> TSWMaterialXNode?
```

### hasDeclaredOutput

```swift title="Declaration"
@objc(hasDeclaredOutput:) public func hasDeclaredOutput(_ name: String?) -> Bool
```

### getNodeDefInputType

```swift title="Declaration"
@objc(getNodeDefInputType:) public func getNodeDefInputType(_ name: String) -> String?
```

### getDefaultInputNode

```swift title="Declaration"
@objc(getDefaultInputNode:) public func getDefaultInputNode(_ name: String) -> TSWNode?
```

### getDefaultInputNodes

```swift title="Declaration"
@objc public func getDefaultInputNodes() -> [String: TSWNode]
```

### getColorSpaceNode

```swift title="Declaration"
@objc public func getColorSpaceNode() -> TSWMaterialXUVSpaceFunction?
```

### logUnsupportedNode

```swift title="Declaration"
@objc public func logUnsupportedNode()
```

### getTextureAddressMode

```swift title="Declaration"
@objc(getTextureAddressMode:) public func getTextureAddressMode(_ inputName: String) -> String
```

### getTextureAddressModes

```swift title="Declaration"
@objc public func getTextureAddressModes() -> TSWMaterialXTextureAddressModes
```

### getValueInput

```swift title="Declaration"
@objc public func getValueInput() -> TSWMaterialXNode
```

### getTexture

```swift title="Declaration"
@objc public func getTexture() -> TSWNode?
```

### getClassFromType

```swift title="Declaration"
@objc(getClassFromType:) public func getClassFromType(_ type: String?) -> TSWMaterialXNodeConverter?
```

### toBooleanNode

```swift title="Declaration"
@objc(toBooleanNode:) public func toBooleanNode(_ node: TSWNode) -> TSWNode
```

### getNode

```swift title="Declaration"
@objc(getNodeWithOut:) public func getNode(out: String?) -> TSWNode
```

### getChildByName

```swift title="Declaration"
@objc(getChildByName:) public func getChildByName(_ name: String) -> TSWMaterialXNode?
```

### getNodes

```swift title="Declaration"
@objc public func getNodes() -> [String: Any]
```

### getInputTypes

```swift title="Declaration"
@objc public func getInputTypes() -> [String: Any]
```

### declaresInput

```swift title="Declaration"
@objc(declaresInput:) public func declaresInput(_ name: String) -> Bool
```

### getNodeByName

```swift title="Declaration"
@objc(getNodeByName:) public func getNodeByName(_ name: String) -> TSWNode?
```

### getNodesByNames

```swift title="Declaration"
@objc(getNodesByNames:) public func getNodesByNames(_ names: [String]) -> [Any]
```

### getValue

```swift title="Declaration"
@objc public func getValue() -> String
```

### getVector

```swift title="Declaration"
@objc public func getVector() -> [CGFloat]
```

### getAttribute

```swift title="Declaration"
@objc(getAttribute:) public func getAttribute(_ name: String) -> String?
```

### getRecursiveAttribute

```swift title="Declaration"
@objc(getRecursiveAttribute:) public func getRecursiveAttribute(_ name: String) -> String?
```

### setMaterial

```swift title="Declaration"
@objc(setMaterial:out:) public func setMaterial(_ material: TSWNodeMaterial, out: String?)
```

### toNodeGraphMaterial

```swift title="Declaration"
@objc public func toNodeGraphMaterial() -> TSWNodeMaterial?
```

### resolveSurfaceShaderNode

```swift title="Declaration"
@objc(resolveSurfaceShaderNode:) public func resolveSurfaceShaderNode(
    _ nodeX: TSWMaterialXNode?
) -> TSWMaterialXNode?
```

### toSurfaceMaterial

```swift title="Declaration"
@objc public func toSurfaceMaterial() -> TSWNodeMaterial?
```

### toMaterials

```swift title="Declaration"
@objc(toMaterialsWithMaterialName:) public func toMaterials(materialName: String?) -> [String: TSWNodeMaterial]
```

### add

```swift title="Declaration"
@objc(add:) public func add(_ materialXNode: TSWMaterialXNode)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

