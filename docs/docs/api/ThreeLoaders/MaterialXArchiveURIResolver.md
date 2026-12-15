---
title: "MaterialXArchiveURIResolver"
sidebar_label: "MaterialXArchiveURIResolver"
description: "Resolves a texture URI through an archive, or returns nil when the URI is not archived."
---

```swift title="Declaration"
public typealias MaterialXArchiveURIResolver = @MainActor (String) -> String?
```

Resolves a texture URI through an archive, or returns `nil` when the URI is not archived.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

