---
title: "MaterialXCompileContext"
sidebar_label: "MaterialXCompileContext"
description: "Shared node compilation context for a MaterialX document."
---

```swift title="Declaration"
public final class MaterialXCompileContext
```

Shared node compilation context for a MaterialX document.

```js
const uvNode = compileContext.getTexcoordNode( 0 );
```

```swift
let uvNode = compileContext.getTexcoordNode(0)
```

## Initializers

### init

```swift title="Declaration"
public init(
    uvSpace: String = "bottom-left",
    compileRegistry: [String: MaterialXCompileHandler]? = nil,
    nodeLibrary: [String: MaterialXLibraryNode] = [:],
)
```

Creates a compile context for a UV space.

```js
const context = createMaterialXCompileContext( 'top-left' );
```

```swift
let context = MaterialXCompileContext(uvSpace: "top-left")
```

## Properties

### compileRegistry

```swift title="Declaration"
public var compileRegistry: [String: MaterialXCompileHandler]
```

Compile handlers keyed by MaterialX node category.

### nodeLibrary

```swift title="Declaration"
public var nodeLibrary: [String: MaterialXLibraryNode]
```

Node library entries keyed by MaterialX node category.

### mxToBottomLeftUvSpace

```swift title="Declaration"
public var mxToBottomLeftUvSpace: MaterialXUVSpaceFunction
```

Maps a UV node into bottom-left UV space.

### mxFromBottomLeftUvSpace

```swift title="Declaration"
public var mxFromBottomLeftUvSpace: MaterialXUVSpaceFunction
```

Maps a UV node from bottom-left UV space.

### getTexcoordNode

```swift title="Declaration"
public var getTexcoordNode: MaterialXTexcoordFunction
```

Returns the texture coordinate node for an index.

### getGeomPropNode

```swift title="Declaration"
public var getGeomPropNode: MaterialXGeomPropFunction
```

Returns the geometric property node for a name.

### mxTransformUv

```swift title="Declaration"
public var mxTransformUv: MaterialXTransformUVFunction
```

Combines a UV scale, a UV offset, and a UV node.

### mxHextileCoord

```swift title="Declaration"
public var mxHextileCoord: MaterialXHextileCoordFunction
```

Computes three hextile samples.

### mxHextileComputeBlendWeights

```swift title="Declaration"
public var mxHextileComputeBlendWeights: MaterialXHextileBlendFunction
```

Computes hextile blend weights.

### invertConstantMatrixValues

```swift title="Declaration"
public var invertConstantMatrixValues: MaterialXMatrixInvertFunction
```

Inverts a constant matrix.

### identityMat3Values

```swift title="Declaration"
public var identityMat3Values: [CGFloat] = materialXIdentityMat3Values
```

The identity matrix values for a 3x3 matrix.

### identityMat4Values

```swift title="Declaration"
public var identityMat4Values: [CGFloat] = materialXIdentityMat4Values
```

The identity matrix values for a 4x4 matrix.

## Methods

### colorSpaceFunction

```swift title="Declaration"
public func colorSpaceFunction(source: String?, target: String?) -> MaterialXUVSpaceFunction?
```

Applies the registered color space function for a source and target color space.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

