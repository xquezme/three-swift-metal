---
title: "TSWMaterialXDocument"
sidebar_label: "TSWMaterialXDocument"
description: "Public class TSWMaterialXDocument in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXDocument: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    manager: TSWLoadingManager?,
    path: String,
    log: TSWMaterialXLog,
    archiveResolver: TSWMaterialXArchiveURIResolver?,
    uvSpace: String,
)
```

## Properties

### manager

```swift title="Declaration"
@objc public var manager: TSWLoadingManager
```

### path

```swift title="Declaration"
@objc public var path: String
```

### log

```swift title="Declaration"
@objc public var log: TSWMaterialXLog
```

### archiveResolver

```swift title="Declaration"
@objc public var archiveResolver: TSWMaterialXArchiveURIResolver?
```

### uvSpace

```swift title="Declaration"
@objc public var uvSpace: String
```

### nodesXLib

```swift title="Declaration"
@objc public var nodesXLib: [String: TSWMaterialXNode]
```

### imageLoader

```swift title="Declaration"
@objc public var imageLoader: TSWImageLoader
```

### textureLoader

```swift title="Declaration"
@objc public var textureLoader: TSWImageBitmapLoader
```

### textureCacheCount

```swift title="Declaration"
@objc public var textureCacheCount: Int
```

### pendingResourcesCount

```swift title="Declaration"
@objc public var pendingResourcesCount: Int
```

### nodeResolver

```swift title="Declaration"
@objc public var nodeResolver: TSWMaterialXNodeResolver?
```

### documentNodeDefs

```swift title="Declaration"
@objc public var documentNodeDefs: [String: TSWMaterialXNodeDef]?
```

### implementationGraphs

```swift title="Declaration"
@objc public var implementationGraphs: [String: TSWMaterialXNode]
```

### implementationGraphNodeCount

```swift title="Declaration"
@objc public var implementationGraphNodeCount: Int
```

### scope

```swift title="Declaration"
@objc public var scope: TSWMaterialXScope?
```

### rootScopeCount

```swift title="Declaration"
@objc public var rootScopeCount: Int
```

### compileContext

```swift title="Declaration"
@objc public var compileContext: TSWMaterialXCompileContext
```

## Methods

### resolveTextureURI

```swift title="Declaration"
@objc(resolveTextureURI:) public func resolveTextureURI(_ uri: String) -> String
```

### indexImplementations

```swift title="Declaration"
@objc(indexImplementations:) public func indexImplementations(_ rootNode: TSWMaterialXNode)
```

### getScope

```swift title="Declaration"
@objc(getScope:) public func getScope(_ materialXNode: TSWMaterialXNode) -> TSWMaterialXScope?
```

### isInScope

```swift title="Declaration"
@objc(isInScope:) public func isInScope(_ materialXNode: TSWMaterialXNode) -> Bool
```

### getCachedNode

```swift title="Declaration"
@objc(getCachedNode:) public func getCachedNode(_ materialXNode: TSWMaterialXNode) -> TSWNode?
```

### setCachedNode

```swift title="Declaration"
@objc(setCachedNode:node:) public func setCachedNode(_ materialXNode: TSWMaterialXNode, node: TSWNode)
```

### compileImplementation

```swift title="Declaration"
@objc(compileImplementation:out:) public func compileImplementation(
    _ materialXNode: TSWMaterialXNode,
    out: String?,
) -> TSWNode?
```

### setImplementationMaterial

```swift title="Declaration"
@objc(setImplementationMaterial:material:out:) public func setImplementationMaterial(
    _ materialXNode: TSWMaterialXNode,
    material: TSWNodeMaterial,
    out: String?,
) -> Bool
```

### resolveImplementationShader

```swift title="Declaration"
@objc(resolveImplementationShader:out:) public func resolveImplementationShader(
    _ materialXNode: TSWMaterialXNode,
    out: String?,
) -> TSWMaterialXNode?
```

### getInterfaceInput

```swift title="Declaration"
@objc(getInterfaceInput:) public func getInterfaceInput(_ materialXNode: TSWMaterialXNode) -> TSWMaterialXNode?
```

### getInterfaceNode

```swift title="Declaration"
@objc(getInterfaceNode:) public func getInterfaceNode(_ materialXNode: TSWMaterialXNode) -> TSWNode?
```

### waitForResources

```swift title="Declaration"
public func waitForResources(completion: @escaping () -> Void)
```

### addMaterialXNode

```swift title="Declaration"
@objc(addMaterialXNode:) public func addMaterialXNode(_ materialXNode: TSWMaterialXNode)
```

### getMaterialXNode

```swift title="Declaration"
@objc(getMaterialXNodeWithNames:) public func getMaterialXNode(_ names: [String]) -> TSWMaterialXNode?
```

### getDocumentNodeDefs

```swift title="Declaration"
@objc public func getDocumentNodeDefs() -> [String: TSWMaterialXNodeDef]
```

### parseNode

```swift title="Declaration"
@objc(parseNode:nodePath:) public func parseNode(
    _ nodeXML: TSWMaterialXXMLNode,
    nodePath: String,
) -> TSWMaterialXNode
```

### parseText

```swift title="Declaration"
public func parseText(
    _ text: String,
    materialName: String?,
    options: TSWMaterialXParseOptions,
) throws -> TSWMaterialXParseResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

