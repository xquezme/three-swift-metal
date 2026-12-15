---
title: "EulerOrder"
sidebar_label: "EulerOrder"
description: "The axis order used by Euler angles."
---

```swift title="Declaration"
public enum EulerOrder: String, Sendable, Hashable, CaseIterable
```

The axis order used by Euler angles.

Each raw value matches the string stored in Three.js `Euler.order`.

```js
const euler = new THREE.Euler( 0, 1, 0, 'YXZ' );
```

```swift
let euler = Euler(0, 1, 0, .yxz)
```

## Enumeration Cases

### xyz

```swift title="Declaration"
case xyz = "XYZ"
case yxz = "YXZ"
case zxy = "ZXY"
case zyx = "ZYX"
case yzx = "YZX"
case xzy = "XZY"
}
```

Defined in `Sources/ThreeMath/Math/EulerOrder.swift` and module `ThreeMath`.

