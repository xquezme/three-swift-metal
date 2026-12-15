---
title: "ColladaVertexWeights"
sidebar_label: "ColladaVertexWeights"
description: "Parsed vertex weights."
---

```swift title="Declaration"
public struct ColladaVertexWeights: Sendable, Equatable
```

Parsed vertex weights.

## Properties

### inputs

```swift title="Declaration"
public var inputs: [String: ColladaVertexWeightInput] = [:]
```

Inputs keyed by semantic.

### vcount

```swift title="Declaration"
public var vcount: [Int]?
```

The vertex influence counts.

### v

```swift title="Declaration"
public var v: [Int]?
```

The flattened vertex weight index list.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

