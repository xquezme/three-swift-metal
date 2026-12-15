---
title: "XRButton"
sidebar_label: "XRButton"
description: "Native equivalent of the WebXR XRButton helper."
---

```swift title="Declaration"
public enum XRButton
```

Native equivalent of the WebXR `XRButton` helper.

## Methods

### createButton

```swift title="Declaration"
public static func createButton(renderer: MetalRenderer, sessionInit: [String: Any] = [:]) -> XRButtonElement
```

Creates a native button that prefers an immersive AR session and falls back to VR.

Defined in `Sources/ThreeLoaders/XR/XRButtons.swift` and module `ThreeLoaders`.

