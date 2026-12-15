---
title: "TSWWebGLXRFallback"
sidebar_label: "TSWWebGLXRFallback"
description: "Public class TSWWebGLXRFallback in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLXRFallback: NSObject
```

## Methods

### setup

```swift title="Declaration"
public static func setup(
    renderer: TSWRenderer,
    createFallbackRenderer: @escaping @MainActor (TSWRenderer) -> TSWRenderer,
    onFallback: @escaping @MainActor (TSWRenderer, TSWRenderer) -> Void,
) -> TSWRenderer
```

Defined in `Sources/ThreeObjC/XR/TSWWebGLXRFallback.swift` and module `ThreeObjC`.

