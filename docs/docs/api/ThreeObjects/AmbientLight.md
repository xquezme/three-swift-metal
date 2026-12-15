---
title: "AmbientLight"
sidebar_label: "AmbientLight"
description: "A light that illuminates all objects in the scene equally."
---

```swift title="Declaration"
open class AmbientLight: Light
```

A light that illuminates all objects in the scene equally.

```js
const light = new THREE.AmbientLight( 0x404040 );
scene.add( light );
```

```swift
let light = AmbientLight(0x404040)
scene.add(light)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeObjects/Lights/AmbientLight.swift` and module `ThreeObjects`.

