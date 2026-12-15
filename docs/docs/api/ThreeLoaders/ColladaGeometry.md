---
title: "ColladaGeometry"
sidebar_label: "ColladaGeometry"
description: "A parsed geometry."
---

```swift title="Declaration"
public struct ColladaGeometry: Sendable, Equatable
```

A parsed geometry.

## Properties

### name

```swift title="Declaration"
public var name: String?
```

The geometry name.

### sources

```swift title="Declaration"
public var sources: [String: ColladaParserSource] = [:]
```

Sources keyed by identifier.

### vertices

```swift title="Declaration"
public var vertices: [String: String] = [:]
```

Vertex source identifiers keyed by semantic.

### primitives

```swift title="Declaration"
public var primitives: [ColladaGeometryPrimitive] = []
```

Geometry primitives.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

