---
title: "MetalAppLifecycle"
sidebar_label: "MetalAppLifecycle"
description: "Tracks application lifecycle transitions and system memory warnings for a Metal render host."
---

```swift title="Declaration"
public final class MetalAppLifecycle
```

Tracks application lifecycle transitions and system memory warnings for a Metal render host.

Observers are registered on the main notification center and forwarded as an `AsyncStream`
of lifecycle events so render hosts can pause, resume, and release GPU resources using
structured concurrency.

## Nested Types

### State

```swift title="Declaration"
public enum State: Sendable, Equatable
```

The coarse application lifecycle state.

#### Enumeration Cases

##### active

```swift title="Declaration"
case active
```

The application is active and accepting events.

##### inactive

```swift title="Declaration"
case inactive
```

The application is transitioning or inactive.

##### background

```swift title="Declaration"
case background
```

The application is in the background.

##### terminated

```swift title="Declaration"
case terminated
```

The application is terminating.

### Event

```swift title="Declaration"
public enum Event: Sendable, Equatable
```

A lifecycle event emitted by the monitor.

#### Enumeration Cases

##### stateChanged

```swift title="Declaration"
case stateChanged(State)
```

The application moved to a new lifecycle state.

##### memoryWarning

```swift title="Declaration"
case memoryWarning
```

The system reported a memory warning.

##### displayConfigurationChanged

```swift title="Declaration"
case displayConfigurationChanged
```

The display configuration or screen parameters changed.

##### reduceMotionChanged

```swift title="Declaration"
case reduceMotionChanged(Bool)
```

The Reduce Motion accessibility setting changed.

## Initializers

### init

```swift title="Declaration"
public init(
    center: NotificationCenter = .default,
    traitsProvider: (@MainActor () -> MetalDisplayTraits)? = nil,
)
```

Creates a lifecycle monitor for the given notification center.

- Parameters:
  - center: The notification center that delivers application lifecycle notifications.
  - traitsProvider: An optional display-traits provider used to read Reduce Motion state.
    Defaults to `MetalDisplayTraits.current`.

## Properties

### state

```swift title="Declaration"
public private(set) var state: State
```

The current application lifecycle state.

### isReduceMotionEnabled

```swift title="Declaration"
public private(set) var isReduceMotionEnabled: Bool
```

Whether the Reduce Motion accessibility setting is currently enabled.

### events

```swift title="Declaration"
public let events: AsyncStream<Event>
```

A stream of lifecycle events. The stream remains open until `stop()` is called.

### isActive

```swift title="Declaration"
public var isActive: Bool
```

Whether the application is currently active.

## Methods

### stop

```swift title="Declaration"
public func stop()
```

Stops observing notifications and finishes the event stream.

Defined in `Sources/ThreeRenderMetal/Platform/MetalAppLifecycle.swift` and module `ThreeRenderMetal`.

