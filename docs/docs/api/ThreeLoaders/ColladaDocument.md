---
title: "ColladaDocument"
sidebar_label: "ColladaDocument"
description: "A parsed Collada document with its library, asset metadata, and XML root."
---

```swift title="Declaration"
public struct ColladaDocument
```

A parsed Collada document with its library, asset metadata, and XML root.

## Properties

### library

```swift title="Declaration"
public var library: ColladaLibrary
```

The parsed library entries.

### asset

```swift title="Declaration"
public var asset: ColladaAsset
```

The asset units and up axis.

### collada

```swift title="Declaration"
public var collada: XMLNode
```

The root `COLLADA` XML element.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

