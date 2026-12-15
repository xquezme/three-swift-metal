---
title: "TSWGLTFLoaderExtension"
sidebar_label: "TSWGLTFLoaderExtension"
description: "Public protocol TSWGLTFLoaderExtension in ThreeObjC."
---

```swift title="Declaration"
public protocol TSWGLTFLoaderExtension: AnyObject
```

## Properties

### name

```swift title="Declaration"
@objc var name: String
```

## Methods

### loadMesh

```swift title="Declaration"
@objc(loadMesh:error:) func loadMesh(_ meshIndex: Int) throws -> TSWObject3D
```

### loadMeshOrNil

```swift title="Declaration"
@objc(loadMeshOrNil:) func loadMeshOrNil(_ meshIndex: Int) -> TSWObject3D?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

