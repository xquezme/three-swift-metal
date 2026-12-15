---
title: "InterpolantEnding"
sidebar_label: "InterpolantEnding"
description: "The boundary behavior for cubic interpolation."
---

```swift title="Declaration"
public enum InterpolantEnding: Int, Sendable, Hashable
```

The boundary behavior for cubic interpolation.

```js
const settings = { endingStart: THREE.ZeroCurvatureEnding, endingEnd: THREE.ZeroCurvatureEnding };
```

```swift
let settings = InterpolantSettings(endingStart: ZeroCurvatureEnding, endingEnd: ZeroCurvatureEnding)
```

## Enumeration Cases

### zeroCurvature

```swift title="Declaration"
case zeroCurvature = 2400
```

### zeroSlope

```swift title="Declaration"
case zeroSlope = 2401
```

### wrapAround

```swift title="Declaration"
case wrapAround = 2402
```

Defined in `Sources/ThreeMath/Interpolants/Interpolant.swift` and module `ThreeMath`.

