---
title: "LoopMode"
sidebar_label: "LoopMode"
description: "The loop mode of an animation action."
---

```swift title="Declaration"
public enum LoopMode: Int, Sendable, Hashable
```

The loop mode of an animation action.

```js
action.setLoop( THREE.LoopPingPong, 3 );
```

```swift
action.setLoop(LoopPingPong, 3)
```

## Enumeration Cases

### once

```swift title="Declaration"
case once = 2200
```

### repeat

```swift title="Declaration"
case `repeat` = 2201
```

### pingPong

```swift title="Declaration"
case pingPong = 2202
```

Defined in `Sources/ThreeAnimation/Core/AnimationConstants.swift` and module `ThreeAnimation`.

