---
title: "LensflareMesh"
sidebar_label: "LensflareMesh"
description: "A lens flare mesh variant with the Three.js LensflareMesh type name."
---

```swift title="Declaration"
public final class LensflareMesh: Lensflare
```

A lens flare mesh variant with the Three.js `LensflareMesh` type name.

```js
const flare = new LensflareMesh();
flare.addElement( new LensflareElement( texture, 512, 0 ) );
```

```swift
let flare = LensflareMesh()
flare.addElement(LensflareElement(texture: texture, size: 512, distance: 0))
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isLensflareMesh

```swift title="Declaration"
public let isLensflareMesh: Bool = true
```

Whether this object is a lens flare mesh.

Defined in `Sources/ThreeHelpers/Effects/LensflareMesh.swift` and module `ThreeHelpers`.

