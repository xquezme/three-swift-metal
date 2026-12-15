---
title: "TSWGLTFGaussianSplatLoaderExtension"
sidebar_label: "TSWGLTFGaussianSplatLoaderExtension"
description: "Public class TSWGLTFGaussianSplatLoaderExtension in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGLTFGaussianSplatLoaderExtension: NSObject, TSWGLTFLoaderExtension
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithParser:) public init(parser: TSWGLTFParser)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### parser

```swift title="Declaration"
@objc public var parser: TSWGLTFParser
```

## Methods

### loadMesh

```swift title="Declaration"
@objc(loadMesh:error:) public func loadMesh(_ meshIndex: Int) throws -> TSWObject3D
```

### loadMeshOrNil

```swift title="Declaration"
@objc(loadMeshOrNil:) public func loadMeshOrNil(_ meshIndex: Int) -> TSWObject3D?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

