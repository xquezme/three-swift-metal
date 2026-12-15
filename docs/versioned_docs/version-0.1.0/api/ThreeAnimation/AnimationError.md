---
title: "AnimationError"
sidebar_label: "AnimationError"
description: "An error raised by the animation module."
---

```swift title="Declaration"
public struct AnimationError: Error, Sendable, Equatable, CustomStringConvertible
```

An error raised by the animation module.

```js
throw new Error( 'THREE.KeyframeTrack: no keyframes in track named opacity' );
```

```swift
throw AnimationError("THREE.KeyframeTrack: no keyframes in track named opacity")
```

## Initializers

### init

```swift title="Declaration"
public init(_ message: String)
```

## Properties

### message

```swift title="Declaration"
public let message: String
```

The error message.

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeAnimation/AnimationConstants.swift` and module `ThreeAnimation`.

