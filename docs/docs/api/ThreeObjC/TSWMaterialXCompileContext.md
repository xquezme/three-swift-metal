---
title: "TSWMaterialXCompileContext"
sidebar_label: "TSWMaterialXCompileContext"
description: "Public class TSWMaterialXCompileContext in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXCompileContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(uvSpace: String)
```

## Properties

### identityMat3Values

```swift title="Declaration"
@objc public var identityMat3Values: [CGFloat]
```

### identityMat4Values

```swift title="Declaration"
@objc public var identityMat4Values: [CGFloat]
```

### compileRegistryKeys

```swift title="Declaration"
@objc public var compileRegistryKeys: [String]
```

### nodeLibraryNames

```swift title="Declaration"
@objc public var nodeLibraryNames: [String]
```

### mxToBottomLeftUvSpace

```swift title="Declaration"
@objc public var mxToBottomLeftUvSpace: TSWMaterialXUVSpaceFunction
```

### mxFromBottomLeftUvSpace

```swift title="Declaration"
@objc public var mxFromBottomLeftUvSpace: TSWMaterialXUVSpaceFunction
```

### getTexcoordNode

```swift title="Declaration"
@objc public var getTexcoordNode: TSWMaterialXTexcoordFunction
```

### getGeomPropNode

```swift title="Declaration"
@objc public var getGeomPropNode: TSWMaterialXGeomPropFunction
```

### mxTransformUv

```swift title="Declaration"
@objc public var mxTransformUv: TSWMaterialXTransformUVFunction
```

### mxHextileCoord

```swift title="Declaration"
@objc public var mxHextileCoord: TSWMaterialXHextileCoordFunction
```

### mxHextileComputeBlendWeights

```swift title="Declaration"
@objc public var mxHextileComputeBlendWeights: TSWMaterialXHextileBlendFunction
```

### invertConstantMatrixValues

```swift title="Declaration"
@objc public var invertConstantMatrixValues: TSWMaterialXMatrixInvertFunction
```

## Methods

### registerCompileHandler

```swift title="Declaration"
public func registerCompileHandler(_ handler: TSWMaterialXCompileHandler, forCategory category: String)
```

### compileHandler

```swift title="Declaration"
public func compileHandler(forCategory category: String) -> TSWMaterialXCompileHandler?
```

### setNodeLibraryEntry

```swift title="Declaration"
public func setNodeLibraryEntry(_ entry: TSWMaterialXLibraryNode, forCategory category: String)
```

### nodeLibraryEntry

```swift title="Declaration"
public func nodeLibraryEntry(forCategory category: String) -> TSWMaterialXLibraryNode?
```

### colorSpaceFunction

```swift title="Declaration"
public func colorSpaceFunction(source: String?, target: String?) -> TSWMaterialXUVSpaceFunction?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

