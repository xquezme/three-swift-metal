---
title: "MaterialXNodeResolver"
sidebar_label: "MaterialXNodeResolver"
description: "Builds a TSL node for a MaterialX node before the built-in node library runs."
---

```swift title="Declaration"
public typealias MaterialXNodeResolver = @MainActor (MaterialXNode, String?) -> Node?
```

Builds a TSL node for a MaterialX node before the built-in node library runs.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

