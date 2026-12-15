---
title: "SceneBackground"
sidebar_label: "SceneBackground"
description: "A value type that can be assigned as a scene background."
---

```swift title="Declaration"
public protocol SceneBackground
```

A value type that can be assigned as a scene background.

Both `Color` and `Texture` conform to this protocol, matching the
Three.js `Scene.background` accepting either a color or a texture.

## Methods

### cloneBackground

```swift title="Declaration"
func cloneBackground() -> any SceneBackground
```

Returns a copy of the background suitable for `Scene.copy`.

Defined in `Sources/ThreeObjects/Scene/Scene.swift` and module `ThreeObjects`.

