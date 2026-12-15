---
title: "LDrawUtils"
sidebar_label: "LDrawUtils"
description: "Utilities for merging LDraw models by material."
---

```swift title="Declaration"
public enum LDrawUtils
```

Utilities for merging LDraw models by material.

```js
const merged = LDrawUtils.mergeObject( model );
scene.add( merged );
```

```swift
let merged = LDrawUtils.mergeObject(model)
scene.add(merged)
```

## Methods

### mergeObject

```swift title="Declaration"
public static func mergeObject(_ object: Object3D) -> Group
```

Merges meshes and line segments by material and returns a new group.

Defined in `Sources/ThreeHelpers/Effects/LDrawUtils.swift` and module `ThreeHelpers`.

