---
title: "Lensflare"
sidebar_label: "Lensflare"
description: "A camera-space lens flare composed of additive flare elements."
---

```swift title="Declaration"
open class Lensflare: Mesh
```

A camera-space lens flare composed of additive flare elements.

Each `LensflareElement` is drawn as a screen-aligned additive sprite along
the line from the flare position through the viewport center.

```js
const lensflare = new Lensflare();
lensflare.addElement( new LensflareElement( textureFlare0, 512, 0 ) );
```

```swift
let lensflare = Lensflare()
lensflare.addElement(LensflareElement(texture: textureFlare0, size: 512, distance: 0))
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isLensflare

```swift title="Declaration"
public let isLensflare: Bool = true
```

Whether this object is a lens flare.

### elements

```swift title="Declaration"
public private(set) var elements: [LensflareElement] = []
```

The flare elements added to this lens flare.

## Methods

### addElement

```swift title="Declaration"
public func addElement(_ element: LensflareElement)
```

Adds a flare element to this lens flare.

### setViewportHeight

```swift title="Declaration"
public func setViewportHeight(_ height: CGFloat)
```

Sets the reference viewport height used to convert element pixel sizes.

### updateSprites

```swift title="Declaration"
public func updateSprites(for camera: Camera)
```

Updates the additive flare sprites for a camera.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases flare resources.

Defined in `Sources/ThreeHelpers/Effects/Lensflare.swift` and module `ThreeHelpers`.

