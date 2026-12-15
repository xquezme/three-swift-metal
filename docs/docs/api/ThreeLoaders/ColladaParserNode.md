---
title: "ColladaParserNode"
sidebar_label: "ColladaParserNode"
description: "A parsed scene node."
---

```swift title="Declaration"
public struct ColladaParserNode: Sendable, Equatable
```

A parsed scene node.

## Properties

### name

```swift title="Declaration"
public var name: String = ""
/// The node type.
```

The node name.

### type

```swift title="Declaration"
public var type: String?
```

### id

```swift title="Declaration"
public var id: String?
```

The node identifier.

### sid

```swift title="Declaration"
public var sid: String?
```

The node side identifier.

### matrix

```swift title="Declaration"
public var matrix: Matrix4 = Matrix4()
```

The accumulated local transform.

### nodes

```swift title="Declaration"
public var nodes: [String] = []
```

Child node identifiers.

### instanceCameras

```swift title="Declaration"
public var instanceCameras: [String] = []
```

Camera instance identifiers.

### instanceControllers

```swift title="Declaration"
public var instanceControllers: [ColladaNodeInstance] = []
```

Controller instances.

### instanceLights

```swift title="Declaration"
public var instanceLights: [String] = []
```

Light instance identifiers.

### instanceGeometries

```swift title="Declaration"
public var instanceGeometries: [ColladaNodeInstance] = []
```

Geometry instances.

### instanceNodes

```swift title="Declaration"
public var instanceNodes: [String] = []
```

Referenced node identifiers.

### transforms

```swift title="Declaration"
public var transforms: [String: String] = [:]
```

Transform element names keyed by side identifier.

### transformData

```swift title="Declaration"
public var transformData: [String: ColladaTransformData] = [:]
```

Transform values keyed by side identifier.

### transformOrder

```swift title="Declaration"
public var transformOrder: [String] = []
```

Transform side identifiers in order.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

