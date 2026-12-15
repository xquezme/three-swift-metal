---
title: "MaterialXCompileHandler"
sidebar_label: "MaterialXCompileHandler"
description: "Compiles a MaterialX node category into a TSL node."
---

```swift title="Declaration"
public typealias MaterialXCompileHandler =
@MainActor @Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?
```

Compiles a MaterialX node category into a TSL node.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

