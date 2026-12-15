---
title: "TextureHelperGPU"
sidebar_label: "TextureHelperGPU"
description: "Displays a texture as a debug plane or box with a node-compatible API."
---

```swift title="Declaration"
public final class TextureHelperGPU: TextureHelper
```

Displays a texture as a debug plane or box with a node-compatible API.

```js
const helper = new TextureHelperGPU( texture, 2, 1 );
scene.add( helper );
```

```swift
let helper = TextureHelperGPU(texture, width: 2, height: 1)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ texture: Texture, width: CGFloat = 1, height: CGFloat = 1, depth: CGFloat = 1)
```

### init (2)

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeHelpers/Pipeline/TextureHelperGPU.swift` and module `ThreeHelpers`.

