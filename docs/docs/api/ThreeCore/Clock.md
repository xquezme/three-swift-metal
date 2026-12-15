---
title: "Clock"
sidebar_label: "Clock"
description: "A clock that tracks elapsed time and frame deltas in seconds."
---

```swift title="Declaration"
public final class Clock
```

A clock that tracks elapsed time and frame deltas in seconds.

```js
const clock = new THREE.Clock();
clock.start();
const delta = clock.getDelta();
```

```swift
let clock = Clock()
clock.start()
let delta = clock.getDelta()
```

Prefer `Timer` for new code.

## Initializers

### init

```swift title="Declaration"
public init(
    _ autoStart: Bool = true,
    now: @escaping () -> CGFloat =
```

## Properties

### autoStart

```swift title="Declaration"
public var autoStart: Bool
```

Whether the clock starts automatically when `getDelta()` is first called.

### startTime

```swift title="Declaration"
public var startTime: CGFloat = 0
```

The time at which `start()` was last called, in milliseconds.

### oldTime

```swift title="Declaration"
public var oldTime: CGFloat = 0
```

The time at which the clock was last sampled, in milliseconds.

### elapsedTime

```swift title="Declaration"
public var elapsedTime: CGFloat = 0
```

The total time the clock has been running, in seconds.

### running

```swift title="Declaration"
public var running: Bool = false
```

Whether the clock is running.

## Methods

### start

```swift title="Declaration"
public func start()
```

Starts the clock.

### stop

```swift title="Declaration"
public func stop()
```

Stops the clock.

### getElapsedTime

```swift title="Declaration"
public func getElapsedTime() -> CGFloat
```

Returns the elapsed time in seconds.

### getDelta

```swift title="Declaration"
public func getDelta() -> CGFloat
```

Returns the delta time in seconds.

Defined in `Sources/ThreeCore/Utilities/Clock.swift` and module `ThreeCore`.

