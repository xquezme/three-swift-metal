---
title: "ColladaGeometryPrimitive"
sidebar_label: "ColladaGeometryPrimitive"
description: "A parsed geometry primitive."
---

```swift title="Declaration"
public struct ColladaGeometryPrimitive: Sendable, Equatable
```

A parsed geometry primitive.

## Properties

### type

```swift title="Declaration"
public var type: String = ""
/// The material symbol.
```

The primitive element name.

### material

```swift title="Declaration"
public var material: String?
```

### count

```swift title="Declaration"
public var count: Int = 0
```

The primitive count.

### inputs

```swift title="Declaration"
public var inputs: [String: ColladaPrimitiveInput] = [:]
```

Inputs keyed by semantic and set.

### stride

```swift title="Declaration"
public var stride: Int = 0
```

The interleaved vertex stride.

### hasUV

```swift title="Declaration"
public var hasUV: Bool = false
```

Whether the primitive has texture coordinates.

### vcount

```swift title="Declaration"
public var vcount: [Int]?
```

The polygon vertex counts.

### p

```swift title="Declaration"
public var p: [Int]?
```

The flattened index list.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

