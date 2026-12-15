---
title: "MaterialXSurfaceApply"
sidebar_label: "MaterialXSurfaceApply"
description: "A surface mapper function that accepts input names and nodes."
---

```swift title="Declaration"
public typealias MaterialXSurfaceApply =
@MainActor (
_ material: NodeMaterial,
_ inputs: [String: Node],
_ log: MaterialXLog,
_ nodeName: String?,
_ authored: [String: Node]
) -> Void
```

A surface mapper function that accepts input names and nodes.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXSurfaceMappings.swift` and module `ThreeLoaders`.

