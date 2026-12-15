---
title: "XRControllerProfileResolver"
sidebar_label: "XRControllerProfileResolver"
description: "Resolves a controller profile name and asset path."
---

```swift title="Declaration"
public typealias XRControllerProfileResolver =
@MainActor (WebXRInputSource, String) async throws -> (profile: String, assetPath: String)
```

Resolves a controller profile name and asset path.

Defined in `Sources/ThreeLoaders/XR/XRControllerModelFactory.swift` and module `ThreeLoaders`.

