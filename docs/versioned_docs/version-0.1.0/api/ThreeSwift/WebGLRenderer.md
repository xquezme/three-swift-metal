---
title: "WebGLRenderer"
sidebar_label: "WebGLRenderer"
description: "Migration alias for the Three.js WebGLRenderer type."
---

```swift title="Declaration"
public typealias WebGLRenderer = ThreeRenderMetal.MetalRenderer
```

Migration alias for the Three.js `WebGLRenderer` type.

ThreeSwift renders only with Metal, so `WebGLRenderer` maps to `MetalRenderer`.
Use this alias when translating code that names the Three.js renderer directly.

Defined in `Sources/ThreeSwift/ThreeSwift.swift` and module `ThreeSwift`.

