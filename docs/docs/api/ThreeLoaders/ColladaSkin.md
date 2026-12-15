---
title: "ColladaSkin"
sidebar_label: "ColladaSkin"
description: "A parsed skin controller."
---

```swift title="Declaration"
public struct ColladaSkin: Sendable, Equatable
```

A parsed skin controller.

## Properties

### sources

```swift title="Declaration"
public var sources: [String: ColladaParserSource] = [:]
```

Sources keyed by identifier.

### bindShapeMatrix

```swift title="Declaration"
public var bindShapeMatrix: [CGFloat]?
```

The bind shape matrix elements.

### joints

```swift title="Declaration"
public var joints: ColladaJoints?
```

The joint inputs.

### vertexWeights

```swift title="Declaration"
public var vertexWeights: ColladaVertexWeights?
```

The vertex weights.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

