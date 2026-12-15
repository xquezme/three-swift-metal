---
title: "LineSegments"
sidebar_label: "LineSegments"
description: "A series of lines drawn between pairs of vertices."
---

```swift title="Declaration"
open class LineSegments: Line
```

A series of lines drawn between pairs of vertices.

```js
const geometry = new THREE.BufferGeometry().setFromPoints( points );
const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
const segments = new THREE.LineSegments( geometry, material );
```

```swift
let geometry = BufferGeometry().setFromPoints(points)
let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
let segments = LineSegments(geometry, material)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Methods

### computeLineDistances

```swift title="Declaration"
public override func computeLineDistances() -> Self
```

Defined in `Sources/ThreeObjects/Lines/LineSegments.swift` and module `ThreeObjects`.

