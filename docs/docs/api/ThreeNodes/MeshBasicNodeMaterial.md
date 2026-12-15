---
title: "MeshBasicNodeMaterial"
sidebar_label: "MeshBasicNodeMaterial"
description: "A node material that renders an unlit diffuse color with optional texture map."
---

```swift title="Declaration"
public final class MeshBasicNodeMaterial: NodeMaterial
```

A node material that renders an unlit diffuse color with optional texture map.

```js
const material = new THREE.MeshBasicNodeMaterial();
material.colorNode = THREE.color( 0x00ff00 );
```

```swift
let material = MeshBasicNodeMaterial()
material.colorNode = color(0x00ff00)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a basic node material.

Defined in `Sources/ThreeNodes/Materials/NodeMaterial.swift` and module `ThreeNodes`.

