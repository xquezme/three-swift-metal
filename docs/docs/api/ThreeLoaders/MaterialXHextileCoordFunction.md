---
title: "MaterialXHextileCoordFunction"
sidebar_label: "MaterialXHextileCoordFunction"
description: "Computes three rotated and scaled hextile samples."
---

```swift title="Declaration"
public typealias MaterialXHextileCoordFunction =
@MainActor @Sendable (Node, Node, Node, Node, Node, Node, Node) -> (
coords: [Node], ddx: [Node], ddy: [Node], weights: Node
)
```

Computes three rotated and scaled hextile samples.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

