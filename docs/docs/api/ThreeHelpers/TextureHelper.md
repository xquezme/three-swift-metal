---
title: "TextureHelper"
sidebar_label: "TextureHelper"
description: "Displays a texture as a debug plane or box."
---

```swift title="Declaration"
public class TextureHelper: Mesh
```

Displays a texture as a debug plane or box.

```js
const helper = new TextureHelper( texture, 2, 1 );
scene.add( helper );
```

```swift
let helper = TextureHelper(texture, width: 2, height: 1)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public init(_ texture: Texture, width: CGFloat = 1, height: CGFloat = 1, depth: CGFloat = 1)
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### texture

```swift title="Declaration"
public let texture: Texture
```

### width

```swift title="Declaration"
public let width: CGFloat
```

### height

```swift title="Declaration"
public let height: CGFloat
```

### depth

```swift title="Declaration"
public let depth: CGFloat
```

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Pipeline/TextureHelper.swift` and module `ThreeHelpers`.

