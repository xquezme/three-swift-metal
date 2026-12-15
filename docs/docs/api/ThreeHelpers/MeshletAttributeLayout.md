---
title: "MeshletAttributeLayout"
sidebar_label: "MeshletAttributeLayout"
description: "Layout of a cached vertex attribute in the meshlet vertex buffer."
---

```swift title="Declaration"
public struct MeshletAttributeLayout: Sendable, Equatable, Hashable
```

Layout of a cached vertex attribute in the meshlet vertex buffer.

## Properties

### offset

```swift title="Declaration"
public var offset: Int
```

The offset in four-component elements from the start of a vertex.

### itemSize

```swift title="Declaration"
public var itemSize: Int
```

The number of components in the attribute.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

