---
title: "Timer"
sidebar_label: "Timer"
description: "A timer with explicit update and query methods."
---

```swift title="Declaration"
public final class Timer
```

A timer with explicit update and query methods.

```js
const timer = new THREE.Timer();
timer.update();
const delta = timer.getDelta();
```

```swift
let timer = Timer()
timer.update()
let delta = timer.getDelta()
```

The browser Page Visibility integration is not available on Apple platforms;
`connect()` and `disconnect()` are retained as no-ops so the API translates.

## Initializers

### init

```swift title="Declaration"
public init(now: @escaping () -> CGFloat =
```

## Methods

### connect

```swift title="Declaration"
public func connect()
```

Connects the timer to a visibility source.

### disconnect

```swift title="Declaration"
public func disconnect()
```

Disconnects the timer from any visibility source.

### getDelta

```swift title="Declaration"
public func getDelta() -> CGFloat
```

Returns the time delta in seconds.

### getElapsed

```swift title="Declaration"
public func getElapsed() -> CGFloat
```

Returns the elapsed time in seconds.

### getTimescale

```swift title="Declaration"
public func getTimescale() -> CGFloat
```

Returns the timescale.

### setTimescale

```swift title="Declaration"
public func setTimescale(_ timescale: CGFloat) -> Self
```

Sets the timescale applied to delta values.

### reset

```swift title="Declaration"
public func reset() -> Self
```

Resets the time computation for the current simulation step.

### dispose

```swift title="Declaration"
public func dispose()
```

Frees internal resources.

### update

```swift title="Declaration"
public func update(_ timestamp: CGFloat? = nil) -> Self
```

Updates the internal state of the timer.

Defined in `Sources/ThreeCore/Utilities/Timer.swift` and module `ThreeCore`.

