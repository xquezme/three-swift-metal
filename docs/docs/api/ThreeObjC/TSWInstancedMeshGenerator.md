---
title: "TSWInstancedMeshGenerator"
sidebar_label: "TSWInstancedMeshGenerator"
description: "Public class TSWInstancedMeshGenerator in ThreeObjC."
---

```swift title="Declaration"
public class TSWInstancedMeshGenerator: NSObject
```

## Properties

### parameters

```swift title="Declaration"
@objc public var parameters: [String: Any]
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry?
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial?
```

### mesh

```swift title="Declaration"
@objc public var mesh: TSWInstancedMesh?
```

## Methods

### build

```swift title="Declaration"
@objc(build:) public func build(_ placements: [TSWMatrix4]) -> TSWInstancedMesh
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

