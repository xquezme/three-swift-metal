---
title: "SpriteFrustumSource"
sidebar_label: "SpriteFrustumSource"
description: "A sprite-like object that supplies its center and world matrix to Frustum."
---

```swift title="Declaration"
public protocol SpriteFrustumSource
```

A sprite-like object that supplies its center and world matrix to `Frustum`.

The concrete `Sprite` in ThreeObjects conforms to this protocol; the math module stays independent of the scene graph.

```js
const frustum = new THREE.Frustum();
const visible = frustum.intersectsSprite( sprite );
```

```swift
let frustum = Frustum()
let visible = frustum.intersectsSprite(sprite)
```

## Properties

### center

```swift title="Declaration"
var center: Vector2
```

### matrixWorld

```swift title="Declaration"
var matrixWorld: Matrix4
```

Defined in `Sources/ThreeMath/Camera/SpriteFrustumSource.swift` and module `ThreeMath`.

