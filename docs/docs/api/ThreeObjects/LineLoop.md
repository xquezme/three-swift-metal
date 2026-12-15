---
title: "LineLoop"
sidebar_label: "LineLoop"
description: "A continuous line that connects the last vertex back to the first."
---

```swift title="Declaration"
open class LineLoop: Line
```

A continuous line that connects the last vertex back to the first.

```js
const geometry = new THREE.BufferGeometry().setFromPoints( points );
const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
const loop = new THREE.LineLoop( geometry, material );
```

```swift
let geometry = BufferGeometry().setFromPoints(points)
let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
let loop = LineLoop(geometry, material)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeObjects/Lines/LineLoop.swift` and module `ThreeObjects`.

