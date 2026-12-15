---
title: "InterpolationMode"
sidebar_label: "InterpolationMode"
description: "The interpolation mode used by a keyframe track."
---

```swift title="Declaration"
public enum InterpolationMode: Int, Sendable, Hashable
```

The interpolation mode used by a keyframe track.

```js
const track = new THREE.NumberKeyframeTrack( '.opacity', [ 0, 1 ], [ 0, 1 ], THREE.InterpolateSmooth );
```

```swift
let track = NumberKeyframeTrack(".opacity", [0, 1], [0, 1], .smooth)
```

## Enumeration Cases

### discrete

```swift title="Declaration"
case discrete = 2300
```

### linear

```swift title="Declaration"
case linear = 2301
```

### smooth

```swift title="Declaration"
case smooth = 2302
```

### bezier

```swift title="Declaration"
case bezier = 2303
```

Defined in `Sources/ThreeAnimation/Core/AnimationConstants.swift` and module `ThreeAnimation`.

