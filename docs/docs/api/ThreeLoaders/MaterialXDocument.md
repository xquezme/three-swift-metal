---
title: "MaterialXDocument"
sidebar_label: "MaterialXDocument"
description: "The parsed MaterialX document graph and its translation state."
---

```swift title="Declaration"
public final class MaterialXDocument
```

The parsed MaterialX document graph and its translation state.

```js
const document = new MaterialXDocument( manager, path, log, null, 'bottom-left' );
const result = document.parse( text );
```

```swift
let document = MaterialXDocument(manager: manager, path: path, log: log)
let result = try document.parse(text)
```

## Initializers

### init

```swift title="Declaration"
public init(
    manager: LoadingManager? = nil,
    path: String = "",
    log: MaterialXLog = MaterialXLog(),
    archiveResolver: MaterialXArchiveURIResolver? = nil,
    uvSpace: String = "bottom-left",
)
```

Creates a MaterialX document.

```js
const document = new MaterialXDocument( manager, 'textures/', log );
```

```swift
let document = MaterialXDocument(manager: manager, path: "textures/", log: log)
```

## Properties

### manager

```swift title="Declaration"
public let manager: LoadingManager
```

The loading manager used for textures.

### path

```swift title="Declaration"
public let path: String
```

The base resource path.

### log

```swift title="Declaration"
public let log: MaterialXLog
```

The diagnostic log.

### archiveResolver

```swift title="Declaration"
public var archiveResolver: MaterialXArchiveURIResolver?
```

Resolves texture URIs through an archive.

### uvSpace

```swift title="Declaration"
public let uvSpace: String
```

The UV space used by the document textures.

### nodesXLib

```swift title="Declaration"
public var nodesXLib: [String: MaterialXNode] = [:]
```

Parsed nodes keyed by document path.

### imageLoader

```swift title="Declaration"
public let imageLoader: ImageLoader
```

The image loader for SVG textures.

### textureLoader

```swift title="Declaration"
public let textureLoader: ImageBitmapLoader
```

The bitmap loader for regular textures.

### textureCache

```swift title="Declaration"
public var textureCache: [String: TextureNode] = [:]
```

Cached texture nodes keyed by URI and address modes.

### pendingResources

```swift title="Declaration"
public var pendingResources: [Task<Void, Never>] = []
```

Pending texture loading tasks.

### nodeResolver

```swift title="Declaration"
public var nodeResolver: MaterialXNodeResolver?
```

Host node resolver.

### documentNodeDefs

```swift title="Declaration"
public var documentNodeDefs: [String: MaterialXNodeDef]?
```

Cached document node definitions.

### implementationGraphs

```swift title="Declaration"
public var implementationGraphs: [String: MaterialXNode] = [:]
```

Implementation nodegraphs keyed by node definition name.

### implementationGraphNodes

```swift title="Declaration"
public var implementationGraphNodes: Set<MaterialXNode> = []
```

Nodegraphs that implement document node definitions.

### scope

```swift title="Declaration"
public var scope: MaterialXScope?
```

The active evaluation scope.

### rootScopes

```swift title="Declaration"
public var rootScopes: [MaterialXNode: MaterialXScope] = [:]
```

Root evaluation scopes keyed by node instance.

### compileContext

```swift title="Declaration"
public let compileContext: MaterialXCompileContext
```

The shared node compilation context.

## Methods

### resolveTextureURI

```swift title="Declaration"
public func resolveTextureURI(_ uri: String) -> String
```

Resolves a texture URI through the archive resolver when one exists.

### indexImplementations

```swift title="Declaration"
public func indexImplementations(_ rootNode: MaterialXNode)
```

Indexes implementation nodegraphs declared in the document.

### getScope

```swift title="Declaration"
public func getScope(_ materialXNode: MaterialXNode) -> MaterialXScope?
```

Returns the evaluation scope for a node instance.

### withScope

```swift title="Declaration"
public func withScope<T>(_ scope: MaterialXScope?, _ callback: () -> T) -> T
```

Runs a callback with the given evaluation scope active.

### isInScope

```swift title="Declaration"
public func isInScope(_ materialXNode: MaterialXNode) -> Bool
```

Returns whether a node belongs to the active implementation graph.

### getCachedNode

```swift title="Declaration"
public func getCachedNode(_ materialXNode: MaterialXNode) -> Node?
```

Returns the cached TSL node for a MaterialX node.

### setCachedNode

```swift title="Declaration"
public func setCachedNode(_ materialXNode: MaterialXNode, node: Node)
```

Sets the cached TSL node for a MaterialX node.

### getGraphOutput

```swift title="Declaration"
public func getGraphOutput(scope: MaterialXScope, out: String?) -> MaterialXNode?
```

Returns the graph output node for an output selector.

### compileImplementation

```swift title="Declaration"
public func compileImplementation(_ materialXNode: MaterialXNode, out: String?) -> Node?
```

Compiles an implementation nodegraph for a node instance.

### setImplementationMaterial

```swift title="Declaration"
public func setImplementationMaterial(
    _ materialXNode: MaterialXNode,
    material: NodeMaterial,
    out: String? = nil,
) -> Bool
```

Applies an implementation graph shader to a material.

### resolveImplementationShader

```swift title="Declaration"
public func resolveImplementationShader(_ materialXNode: MaterialXNode, out: String? = nil) -> MaterialXNode?
```

Resolves the surface shader node of an implementation graph.

### getInterfaceInput

```swift title="Declaration"
public func getInterfaceInput(_ materialXNode: MaterialXNode) -> MaterialXNode?
```

Resolves an interface name to the node instance input.

### getInterfaceNode

```swift title="Declaration"
public func getInterfaceNode(_ materialXNode: MaterialXNode) -> Node?
```

Resolves an interface name to the node instance input node.

### waitForResources

```swift title="Declaration"
public func waitForResources() async
```

Waits for all pending texture resources.

```js
await document.waitForResources();
```

```swift
await document.waitForResources()
```

### addMaterialXNode

```swift title="Declaration"
public func addMaterialXNode(_ materialXNode: MaterialXNode)
```

Registers a MaterialX node in the document node map.

### getMaterialXNode

```swift title="Declaration"
public func getMaterialXNode(_ names: String...) -> MaterialXNode?
```

Returns a parsed node by path components.

### getMaterialXNode (2)

```swift title="Declaration"
public func getMaterialXNode(_ names: [String]) -> MaterialXNode?
```

Returns a parsed node by path components.

### getDocumentNodeDefs

```swift title="Declaration"
public func getDocumentNodeDefs() -> [String: MaterialXNodeDef]
```

Converts document node definitions to the standard library registry format.

### parseNode

```swift title="Declaration"
public func parseNode(_ nodeXML: MaterialXXMLNode, nodePath: String = "") -> MaterialXNode
```

Parses an XML node and its descendants into a MaterialX node tree.

### parse

```swift title="Declaration"
public func parse(
    _ text: String,
    materialName: String? = nil,
    options: MaterialXParseOptions = MaterialXParseOptions(),
) throws -> MaterialXParseResult
```

Parses a MaterialX document and returns its materials and diagnostics.

```js
const { materials, log, errors, warnings } = document.parse( text );
```

```swift
let result = try document.parse(text)
let materials = result.materials
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

