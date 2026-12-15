---
title: "InterpolantSettings"
sidebar_label: "InterpolantSettings"
description: "The boundary settings used by an interpolant."
---

```swift title="Declaration"
public struct InterpolantSettings: Sendable, Equatable, Hashable
```

The boundary settings used by an interpolant.

```js
const settings = { endingStart: THREE.ZeroSlopeEnding, endingEnd: THREE.WrapAroundEnding };
```

```swift
let settings = InterpolantSettings(endingStart: .zeroSlope, endingEnd: .wrapAround)
```

## Initializers

### init

```swift title="Declaration"
public init(
    endingStart: InterpolantEnding = .zeroCurvature,
    endingEnd: InterpolantEnding = .zeroCurvature
)
```

## Properties

### endingStart

```swift title="Declaration"
public var endingStart: InterpolantEnding
```

### endingEnd

```swift title="Declaration"
public var endingEnd: InterpolantEnding
```

Defined in `Sources/ThreeMath/Interpolant.swift` and module `ThreeMath`.

