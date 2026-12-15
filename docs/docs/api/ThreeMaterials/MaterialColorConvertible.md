---
title: "MaterialColorConvertible"
sidebar_label: "MaterialColorConvertible"
description: "A color value accepted by material parameter initializers."
---

```swift title="Declaration"
public protocol MaterialColorConvertible: Sendable
```

A color value accepted by material parameter initializers.

Color parameters accept a `Color`, a hexadecimal integer, or a CSS color
string, matching the values accepted by `Color#set`.

```js
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
```

```swift
let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
```

## Properties

### materialColor

```swift title="Declaration"
var materialColor: Color
```

The resolved color value.

Defined in `Sources/ThreeMaterials/Core/MaterialColorConvertible.swift` and module `ThreeMaterials`.

