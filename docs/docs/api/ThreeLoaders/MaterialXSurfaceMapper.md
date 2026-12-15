---
title: "MaterialXSurfaceMapper"
sidebar_label: "MaterialXSurfaceMapper"
description: "A registered surface category and its mapper."
---

```swift title="Declaration"
public struct MaterialXSurfaceMapper
```

A registered surface category and its mapper.

## Properties

### category

```swift title="Declaration"
public let category: String
```

The MaterialX surface category name.

## Methods

### apply

```swift title="Declaration"
public func apply(
    _ material: NodeMaterial,
    _ inputs: [String: Node],
    _ log: MaterialXLog,
    _ nodeName: String?,
    _ authored: [String: Node],
    _ inputTypes: [String: String] = [:],
)
```

Applies this mapper to a material.

```js
surfaceMapper.apply( material, inputs, log, nodeName, authored, inputTypes );
```

```swift
surfaceMapper.apply(material, inputs, log, nodeName, authored, inputTypes)
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXSurfaceMappings.swift` and module `ThreeLoaders`.

