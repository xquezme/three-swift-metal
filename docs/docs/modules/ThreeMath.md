---
title: ThreeMath
sidebar_label: ThreeMath
description: Vectors, matrices, colors, and geometry math following the Three.js API.
sidebar_position: 2
---
Use vectors, matrices, quaternions, colors, and geometry math as Float32 simd value types.

## Example

```js
const v = new THREE.Vector3( 1, 2, 3 );
const length = v.length();
```

```swift
var v = Vector3(1, 2, 3)
let length = v.length()
```

## Color

```js
const color = new THREE.Color( 0xff0000 );
color.convertLinearToSRGB();
```

```swift
var color = Color(0xFF0000)
color.convertLinearToSRGB()
```
