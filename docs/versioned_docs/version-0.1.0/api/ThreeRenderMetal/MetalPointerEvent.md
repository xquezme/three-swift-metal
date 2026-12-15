---
title: "MetalPointerEvent"
sidebar_label: "MetalPointerEvent"
description: "A pointer or touch event delivered by a platform view."
---

```swift title="Declaration"
public struct MetalPointerEvent: Sendable, Equatable
```

A pointer or touch event delivered by a platform view.

## Nested Types

### Phase

```swift title="Declaration"
public enum Phase: Sendable, Equatable
```

The pointer event phase.

#### Enumeration Cases

##### began

```swift title="Declaration"
case began
```

A pointer or touch began.

##### moved

```swift title="Declaration"
case moved
```

A pointer or touch moved.

##### ended

```swift title="Declaration"
case ended
```

A pointer or touch ended.

##### cancelled

```swift title="Declaration"
case cancelled
```

A pointer or touch was cancelled.

##### hover

```swift title="Declaration"
case hover
```

A pointer hovered without a button press.

## Initializers

### init

```swift title="Declaration"
public init(
    phase: Phase,
    location: MetalPoint,
    pixelLocation: MetalPoint,
    button: MetalPointerButton = .primary,
    modifiers: MetalModifiers = [],
    timestamp: TimeInterval = 0,
    pointerId: Int = 0,
    pressure: Double = 0
)
```

Creates a pointer event.

## Properties

### phase

```swift title="Declaration"
public let phase: Phase
```

The event phase.

### location

```swift title="Declaration"
public let location: MetalPoint
```

The location in logical view coordinates.

### pixelLocation

```swift title="Declaration"
public let pixelLocation: MetalPoint
```

The location in drawable pixel coordinates.

### button

```swift title="Declaration"
public let button: MetalPointerButton
```

The button associated with the event.

### modifiers

```swift title="Declaration"
public let modifiers: MetalModifiers
```

The active modifier keys.

### timestamp

```swift title="Declaration"
public let timestamp: TimeInterval
```

The event timestamp in seconds.

### pointerId

```swift title="Declaration"
public let pointerId: Int
```

The pointer or touch identifier.

### pressure

```swift title="Declaration"
public let pressure: Double
```

The normalized pressure for touch or force-capable pointers.

Defined in `Sources/ThreeRenderMetal/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

